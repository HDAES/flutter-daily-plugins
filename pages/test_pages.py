"""Unit tests for index generation and staging. No browser, Flutter or network needed."""
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import build


class PagesTests(unittest.TestCase):
    def setUp(self):
        self.holder = tempfile.TemporaryDirectory()
        self.addCleanup(self.holder.cleanup)
        self.root = Path(self.holder.name)
        self.repo = 'https://github.com/HDAES/flutter-daily-plugins'

    def snapshot(self, duplicate=False):
        rows = []
        for number, name in [('021', 'app_button'), ('022', 'native_only')]:
            directory = f'day{number}_{name}'
            folder = self.root / directory
            (folder / 'lib').mkdir(parents=True)
            (folder / 'README.md').touch()
            rows.append(f'| {number} | 中文 / English | [Day {number}]({directory}/README.md) |')
        if duplicate:
            rows.append(rows[0])
        (self.root / 'README.md').write_text('\n'.join(rows), encoding='utf-8')
        return build.catalog(self.root, self.repo, 'main')

    def test_repository_index(self):
        rows = build.catalog(build.ROOT, self.repo, 'main')
        main = next(r for r in rows if r['id'] == '021')
        self.assertTrue(main['eligible'])
        day22 = next(r for r in rows if r['id'] == '022')
        self.assertTrue(day22['eligible'])
        self.assertEqual(day22['category'], '界面组件')
        self.assertTrue(main['source'].endswith('/day021_app_button/lib'))
        self.assertIn('$FLUTTER_BASE_HREF', build.read(build.ROOT / 'ci/web-index.html'))

    def test_default_is_source_only(self):
        extra, primary = self.snapshot()
        self.assertFalse(extra['eligible'])
        self.assertFalse(extra['live'])
        self.assertEqual(primary['title'], '中文')
        self.assertEqual(extra['en'], 'English')

    def test_duplicate_day(self):
        with self.assertRaises(ValueError):
            self.snapshot(True)

    def test_escape_and_preview_isolation(self):
        rows = self.snapshot()
        rows[0]['title'] = '</script><script>alert(1)</script>'
        html = build.render(rows, self.repo, False)
        self.assertNotIn(rows[0]['title'], html)
        self.assertNotIn('function sample()', html)
        self.assertIn('function sample()', build.render(rows, self.repo, True))
        self.assertNotIn('__DATA__', html)

    def test_invalid_paths(self):
        for text in ('../repo', '/a/../b/', '/x//b', 'https://host/', '/a b/'):
            with self.assertRaises(ValueError):
                build.prefix(text)

    def test_staging_with_stub_compiler(self):
        rows = self.snapshot()
        (self.root / 'ci').mkdir()
        (self.root / 'ci/web-index.html').write_text(
            build.read(build.ROOT / 'ci/web-index.html'), encoding='utf-8')

        def fake_flutter(command, cwd, **kwargs):
            if command[1] != 'build':
                return
            href = command[command.index('--base-href') + 1]
            dest = cwd / 'build/web'
            (dest / 'canvaskit').mkdir(parents=True)
            (dest / 'canvaskit/canvaskit.wasm').touch()
            (dest / 'main.dart.js').touch()
            (dest / 'main.dart.js.map').touch()
            (dest / 'flutter_bootstrap.js').touch()
            (dest / 'index.html').write_text(
                build.read(cwd / 'web/index.html').replace('$FLUTTER_BASE_HREF', href),
                encoding='utf-8')

        with patch.object(build, 'ROOT', self.root), patch.object(
                build.subprocess, 'run', side_effect=fake_flutter):
            for i, (raw, base) in enumerate([('', '/'), ('/', '/'),
                                             ('/flutter-daily-plugins', '/flutter-daily-plugins/'),
                                             ('/test/path/', '/test/path/')]):
                out = self.root / f'out{i}'
                for row in rows:
                    build.compile_day(row, build.prefix(raw), out)
                self.assertTrue((out / 'engine/canvaskit/canvaskit.wasm').is_file())
                for row in rows:
                    demo = out / 'demo' / row['id']
                    self.assertIn(base + 'demo/' + row['id'] + '/', build.read(demo / 'index.html'))
                    self.assertFalse((demo / 'canvaskit').exists())
                    self.assertFalse((demo / 'main.dart.js.map').exists())
                    self.assertFalse((self.root / row['dir'] / 'web').exists())


if __name__ == '__main__':
    unittest.main()

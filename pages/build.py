"""Build from an existing Flutter Daily checkout. No writes to the day directories."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import threading

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PRIMARY = '021'
DEFAULT = 'HDAES/flutter-daily-plugins'
ROW = re.compile(
    r'^\|\s*(\d{3})\s*\|\s*([^|]+?)\s*\|\s*\[Day\s+(\d{3})\]'
    r'\((day(\d{3})_[a-z0-9_]+)/README\.md\)\s*\|\s*$'
)


def read(p):
    return p.read_text(encoding='utf-8')


def prefix(path):
    path = path.strip('/')
    if path and any(not re.fullmatch(r'[\w.-]+', s, re.ASCII) or s in ('.', '..')
                    for s in path.split('/')):
        raise ValueError(f'Invalid Pages path {path!r}')
    return '/' + path + '/' if path else '/'


def catalog(root, repo, ref):
    config = json.loads(read(HERE / 'examples.json'))
    rows = {}
    for line in read(root / 'README.md').splitlines():
        line = line.strip()
        if not re.match(r'^\|\s*\d{3}\s*\|', line):
            continue
        match = ROW.fullmatch(line)
        if not match:
            raise ValueError('Unexpected README entry: ' + line)
        number, topic, label, directory, suffix = match.groups()
        if not number == label == suffix or number in rows or not 1 <= int(number) <= 100:
            raise ValueError('Invalid or duplicate Day: ' + line)
        conf = config.get(directory, {})
        title, _, en = topic.partition(' / ')
        folder = root / directory
        if not (folder / 'README.md').is_file() or not (folder / 'lib').is_dir():
            raise FileNotFoundError(f'Incomplete README target {directory}')
        rows[number] = dict(
            id=number, title=title.strip(), en=en.strip(), dir=directory,
            category=conf.get('category', '其他'),
            hint=conf.get('hint', '请查看示例说明，确认运行平台和所需环境。'),
            eligible=conf.get('web') is True, live=False,
            source=f'{repo}/tree/{ref}/{directory}/lib',
            doc=f'{repo}/blob/{ref}/{directory}/README.md')
    if PRIMARY not in rows or rows[PRIMARY]['dir'] != 'day021_app_button':
        raise ValueError('Day 021 missing or renamed. Check README and examples.json.')
    return [rows[k] for k in sorted(rows, reverse=True)]


def render(items, repo, preview):
    data = json.dumps(dict(items=items, repo=repo, preview=preview), ensure_ascii=False)
    script = read(HERE / 'site.js')
    if preview:
        script += '\n' + read(HERE / 'preview.js')
    return (read(HERE / 'index.html').replace('/*STYLE*/', read(HERE / 'style.css'))
            .replace('/*SCRIPT*/', script).replace('__DATA__', data.replace('<', r'\u003c')))


def compile_day(row, base, site):
    number = row['id']
    source = ROOT / row['dir']
    href = f'{base}demo/{number}/'
    out = site / 'demo' / number
    with tempfile.TemporaryDirectory() as work:
        proj = Path(work) / source.name
        shutil.copytree(source, proj, ignore=shutil.ignore_patterns(
            'build', '.dart_tool', '.git', '.idea', '.flutter-plugins*', 'coverage'))
        web = proj / 'web'
        web.mkdir(exist_ok=True)
        index = web / 'index.html'
        if not index.exists():
            shutil.copyfile(ROOT / 'ci/web-index.html', index)
        template = read(index)
        if '<base href="$FLUTTER_BASE_HREF">' not in template or 'src="flutter_bootstrap.js"' not in template:
            raise ValueError('Review custom web/index.html and its base tag')
        if (web / 'flutter_bootstrap.js').exists():
            raise ValueError('Review custom bootstrap before enabling Web')
        shutil.copyfile(HERE / 'flutter_bootstrap.js', web / 'flutter_bootstrap.js')

        def run(*args):
            subprocess.run(['flutter', *args], cwd=proj, check=True, timeout=600)

        run('pub', 'get')
        if number == PRIMARY:
            run('analyze', '--no-pub', '--no-fatal-infos')
            run('test', '--no-pub', '--reporter', 'expanded')
        run('build', 'web', '--release', '--no-pub', '--no-web-resources-cdn',
            '--dart-define=DEMO_CAPTURE=true', '--base-href', href)
        built = proj / 'build/web'
        if f'<base href="{href}">' not in read(built / 'index.html'):
            raise ValueError(f'Unexpected base href, expected {href}')
        for file in ('flutter_bootstrap.js', 'main.dart.js', 'canvaskit/canvaskit.wasm'):
            if not (built / file).is_file():
                raise ValueError('Missing ' + file)
        engine = site / 'engine/canvaskit'
        if not engine.exists():
            shutil.copytree(built / 'canvaskit', engine, ignore=shutil.ignore_patterns('*.map'))
        for file in built.iterdir():
            if file.name == 'canvaskit' or file.name.endswith('.map'):
                continue
            out.mkdir(parents=True, exist_ok=True)
            if file.is_dir():
                shutil.copytree(file, out / file.name, ignore=shutil.ignore_patterns('*.map'))
            else:
                shutil.copyfile(file, out / file.name)


def verify(browser, url, number):
    page = browser.new_page(viewport={'width': 540, 'height': 960})
    problems = []
    page.on('pageerror', lambda error: problems.append(str(error)))
    page.on('response', lambda r: problems.append(str(r.status) + ' ' + r.url)
            if r.status >= 400 and r.url.startswith(url) else None)
    try:
        page.goto(f'{url}demo/{number}/', wait_until='domcontentloaded')
        page.wait_for_function('window.dailyReady === true', timeout=90000)
        if number == PRIMARY:
            def node(name):
                return page.locator(f'[flt-semantics-identifier="{name}"]').first

            def wait(name):
                node(name).wait_for(state='attached', timeout=15000)

            def click(name):
                wait(name)
                box = node(name).bounding_box()
                if not box or min(box['width'], box['height']) <= 0:
                    raise ValueError('Missing control: ' + name)
                page.mouse.click(box['x'] + box['width']/2, box['y'] + box['height']/2)

            wait('state-ready')
            wait('preview-count-0')
            click('save-button')
            wait('state-saving')
            wait('state-saved')
            click('secondary-button')
            wait('preview-count-1')
        if problems:
            raise RuntimeError(problems)
    finally:
        page.close()


def verify_home(browser, url):
    page = browser.new_page(viewport={'width': 390, 'height': 844})
    try:
        page.goto(url)
        for width in (375, 768, 1366, 390):
            page.set_viewport_size({'width': width, 'height': 844})
            if page.evaluate("document.documentElement.scrollWidth > window.innerWidth + 1"):
                raise ValueError(f'Horizontal overflow at {width}px')
            if os.getenv('PAGES_SCREENSHOTS'):
                captures = Path(os.environ['PAGES_SCREENSHOTS'])
                captures.mkdir(parents=True, exist_ok=True)
                page.screenshot(path=str(captures / f'catalog-{width}.png'))
        page.locator('#query').fill('Day 021')
        if page.locator('article').count() != 1:
            raise ValueError('Unexpected search result')
        page.locator('#available').check()
        page.locator('#item-021 a[href="#day=021"]').click()
        page.wait_for_selector('#stage iframe')
        page.locator('#slow').wait_for(state='detached', timeout=90000)
        page.frame_locator('iframe').locator('[flt-semantics-identifier="state-ready"]').first.wait_for(
            state='attached', timeout=30000)
        page.locator('#back').click()
        page.locator('#item-021').wait_for()
    finally:
        page.close()


class Quiet(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def build(args, rows, repo):
    from playwright.sync_api import sync_playwright, Error
    base = prefix(args.base_path)
    failed = []
    root = args.out.resolve()
    site = root / base.strip('/')
    if root.exists() and any(root.iterdir()):
        raise ValueError(f'Use a new or empty output directory: {root}')
    site.mkdir(parents=True, exist_ok=True)
    order = sorted(rows, key=lambda d: d['id'] != PRIMARY)
    with ThreadingHTTPServer(('127.0.0.1', 0), partial(Quiet, directory=str(root))) as http, \
            sync_playwright() as playwright:
        threading.Thread(target=http.serve_forever, daemon=True).start()
        url = f'http://127.0.0.1:{http.server_port}{base}'
        browser = playwright.chromium.launch(args=['--disable-dev-shm-usage'])
        try:
            for row in order:
                number = row['id']
                if not row['eligible'] or (args.primary_only and number != PRIMARY):
                    if number == PRIMARY:
                        raise ValueError('Day 021 must be enabled')
                    continue
                print('Building', row['dir'], flush=True)
                try:
                    compile_day(row, base, site)
                    verify(browser, url, number)
                    row['live'] = True
                except (subprocess.SubprocessError, ValueError, OSError, RuntimeError, Error) as exc:
                    if number == PRIMARY or args.strict:
                        raise
                    failed.append(number)
                    print(f'::warning::Day {number} source only. See build log.')
                    print(exc)
                    folder = site / 'demo' / number
                    if folder.exists():
                        shutil.rmtree(folder)
            (site / 'index.html').write_text(render(rows, repo, False), encoding='utf-8')
            verify_home(browser, url)
        finally:
            browser.close()
            http.shutdown()
    size = sum(p.stat().st_size for p in site.rglob('*') if p.is_file())
    if size > 950_000_000:
        raise ValueError('Site exceeds the local 950 MB budget. Reduce enabled examples.')
    active = [r['id'] for r in rows if r['live']]
    summary = (f"## Flutter Daily Pages\n\nWeb ({len(active)}): {', '.join(active)}\n\n"
               f"Fallback after failure: {', '.join(failed) or 'none'}\n\n"
               f"Catalog: {len(rows)} · {size/1e6:.1f} MB · base `{base}`\n")
    print(summary, site)
    if os.getenv('GITHUB_STEP_SUMMARY'):
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as f:
            f.write(summary)
    if os.getenv('GITHUB_OUTPUT'):
        with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as f:
            f.write(f'site={site}\n')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--preview', action='store_true', help='HTML preview only, no Flutter')
    parser.add_argument('--primary-only', action='store_true', help='Only compile Day 021')
    parser.add_argument('--strict', action='store_true', help='Fail on any eligible example error')
    parser.add_argument('--out', type=Path, required=True, help='Fresh HTTP server root')
    parser.add_argument('--base-path', default='/flutter-daily-plugins')
    args = parser.parse_args()
    slug = os.environ.get('GITHUB_REPOSITORY', DEFAULT)
    ref = os.environ.get('GITHUB_SHA', 'main')
    if not re.fullmatch(r'[\w.-]+/[\w.-]+', slug) or not re.fullmatch(r'main|[a-f0-9]{40}', ref):
        raise ValueError('Unexpected GitHub repository or SHA')
    repo = 'https://github.com/' + slug
    rows = catalog(ROOT, repo, ref)
    if args.preview:
        args.out.mkdir(parents=True, exist_ok=True)
        with (args.out / 'index.html').open('x', encoding='utf-8') as f:
            f.write(render(rows, repo, True))
    else:
        build(args, rows, repo)


if __name__ == '__main__':
    main()

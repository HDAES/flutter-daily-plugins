# 贡献指南 / Contributing to Flutter Daily Plugins

欢迎使用中文或英文贡献。 / Contributions in Chinese or English are welcome.

## 贡献方式 / Ways to contribute

- 使用 [Issues](https://github.com/HDAES/flutter-daily-plugins/issues) 报告可复现的 Bug、推荐日更主题、提出兼容性改进。Report reproducible bugs, suggest topics or improve compatibility.
- 修正示例、测试、文档或 Web 演示。Improve examples, tests, documentation or Web demos.
- 较大的改动请先提出 Issue，由维护者确认范围后再开始。Discuss substantial changes in an issue first.

## 开发流程 / Development workflow

1. Fork 仓库，从最新 `main` 创建分支。Fork and branch from the latest main.
2. 为改动补充测试和文档；不要在同一个 PR 混入不相关改动。Include tests and notes; keep PRs focused.
3. 在修改的示例目录执行以下检查。Run the checks in each changed example:
   ```bash
   flutter pub get
   dart format lib test
   flutter analyze --no-pub
   flutter test --no-pub
   ```
4. 提交 PR，关联相关 Issue，并说明测试结果、平台限制及未验证项。Open a PR, link related issues and list test results, platform limits and unverified items.

## 新增日更示例 / Adding a daily example

先与维护者确认主题和编号，避免与日更任务冲突。 / Coordinate the topic and day number with the maintainer to avoid collisions with scheduled updates.

- 新建 `dayNNN_short_topic/`，包含独立 `pubspec.yaml`、`lib/`、`test/` 和 `README.md`。
- 保持示例聚焦一个可解决的问题，优先使用 Flutter 原生 API 并提供可理解的测试。
- 按 README 现有格式补充唯一目录行（编号三位、主题中英文、相对链接）。Pages 目录会解析此表。
- `capture.py` 和 `post.md` 可选；有 capture.py 时 CI 会真实操作浏览器，可复用 `ci/capture_utils.py`。不要在示例或素材中写入真实密钥、密码或个人信息。
- 需要在线体验时，在 `pages/examples.json` 增加对应目录的分类、操作提示和 `"web": true`；只有通过真实构建及浏览器检查后才会展示在线入口。

Create a self-contained `dayNNN_short_topic/` with a pubspec, source, tests and README. Add a unique bilingual row using the exact existing root README format. Optionally add browser capture and social-post files. To enable Web eligibility, register the example in `pages/examples.json` and describe its interaction and known limitations. Failed builds remain source-only.

## Pages 验证 / Pages verification

```bash
python -m unittest discover -s pages -p 'test_*.py' -v
python pages/build.py --preview --out /tmp/flutter-daily-preview
```

HTML preview is not a live Flutter build. 完整 Web 流程由 [Flutter Daily Pages](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-pages.yml) 验证；未通过的示例不可标记为在线可用。

## 审核与许可 / Review and licensing

- 尊重其他参与者，具体描述问题，不分享个人隐私或生产系统凭证。Be respectful and keep secrets and personal data out of reports and demos.
- 不提交没有权利再分发的第三方代码或素材；说明新增依赖和版权来源。Only submit material you have permission to contribute; identify new dependencies and attribution needs.
- 对原创贡献，提交即表示你同意其按本仓库 [MIT 许可证](LICENSE) 发布。By contributing original material, you agree to license it under this repository's MIT license.
- 维护者会根据影响范围、可复现性、测试覆盖和清晰度审核；不承诺特定响应时间。The maintainer reviews scope, reproducibility, tests and clarity; no guaranteed response time.

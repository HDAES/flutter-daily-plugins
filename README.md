# Flutter Daily Plugins · Flutter 每日小技巧

[![Flutter CI](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-content.yml/badge.svg)](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-content.yml)
[![Flutter Pages](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-pages.yml/badge.svg)](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-pages.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**100 天 Flutter 实战挑战：每天解决一个真实开发问题。**

**100 days of Flutter: one practical development problem at a time.**

[示例目录 / Examples](#目录--index) · [在线体验 / Live demos](https://hdaes.github.io/flutter-daily-plugins/) · [参与贡献 / Contributing](CONTRIBUTING.md) · [问题反馈 / Issues](https://github.com/HDAES/flutter-daily-plugins/issues)

## 项目介绍 / About

Flutter Daily Plugins 是面向 Flutter 开发者的独立可运行示例集合。它将常见业务问题拆解为小型示例，提供可阅读的 Dart 源码、使用说明和 Widget 测试，方便学习、验证与复用。优先使用 Flutter 原生 API；这不是一个需要整体安装的 pub.dev 插件，也不是完整的生产应用。

Flutter Daily Plugins is a collection of standalone, runnable examples for Flutter developers. Each lesson focuses on a common application-development problem, with Dart source code, usage notes and widget tests. Native Flutter APIs are preferred where practical. This is a learning and reference repository, not a single installable pub.dev package or production-ready application.

- **学习 / Learn:** 按 Day 编号或主题学习可复用技巧。Explore by day or topic.
- **运行 / Run:** 每个示例拥有独立的 `pubspec.yaml`、`lib/` 和 `test/`。Run examples independently.
- **验证 / Verify:** GitHub Actions 自动分析、测试，并为支持 Web 的示例生成演示素材。Automated analysis, tests and browser captures for supported demos.
- **反馈 / Improve:** 欢迎报告问题、提出新主题或提交改进。Issues, suggestions and PRs are welcome.

## 目录 / Index

| Day | 主题 / Topic | 示例 / Example |
| --- | --- | --- |
| 001 | 防止按钮重复点击 / Prevent duplicate submissions | [Day 001](day001_prevent_duplicate_click/README.md) |
| 002 | 点击空白区域收起键盘 / Dismiss keyboard on background tap | [Day 002](day002_dismiss_keyboard/README.md) |
| 003 | 搜索输入框防抖 / Debounced search | [Day 003](day003_search_debounce/README.md) |
| 004 | 一键复制文本与剪贴板 / Copy to clipboard | [Day 004](day004_copy_clipboard/README.md) |
| 005 | 验证码倒计时 / Verification code countdown | [Day 005](day005_verification_countdown/README.md) |
| 006 | 全局 Toast 消息提示 / Global floating SnackBar | [Day 006](day006_global_toast/README.md) |
| 007 | 全局 Loading 加载弹窗 / Global loading overlay | [Day 007](day007_global_loading/README.md) |
| 008 | 全局异常处理 / Global error reporting | [Day 008](day008_global_error/README.md) |
| 009 | 表单输入校验 / Form validation | [Day 009](day009_form_validation/README.md) |
| 010 | 双击返回退出应用 / Double back to exit | [Day 010](day010_double_back_exit/README.md) |
| 011 | 列表分页与加载更多 / List pagination and load more | [Day 011](day011_list_pagination/README.md) |
| 012 | 空数据与异常状态封装 / Async list states | [Day 012](day012_empty_error_state/README.md) |
| 013 | 下拉刷新与列表数据重置 / Pull to refresh and reset pagination | [Day 013](day013_pull_to_refresh/README.md) |
| 014 | 网络请求超时与重试机制 / Request timeout and retry | [Day 014](day014_request_retry/README.md) |
| 015 | 本地数据缓存封装 / Persistent local cache with TTL | [Day 015](day015_local_cache/README.md) |
| 016 | App 生命周期监听 / App lifecycle listener | [Day 016](day016_app_lifecycle/README.md) |
| 017 | 全局主题与深色模式切换 / Global theme and dark mode | [Day 017](day017_theme_mode/README.md) |
| 018 | 路由参数传递与结果回调 / Typed route arguments and results | [Day 018](day018_route_result/README.md) |
| 019 | 网络连接状态与离线提示 / Network status and offline banner | [Day 019](day019_network_status/README.md) |
| 020 | 全局国际化与多语言切换 / App localization | [Day 020](day020_localization/README.md) |
| 021 | 通用按钮组件封装 / Reusable app button | [Day 021](day021_app_button/README.md) |
| 022 | 通用输入框组件封装 / Reusable app text field | [Day 022](day022_app_text_field/README.md) |
| 023 | 骨架屏加载效果 / Skeleton loading with shimmer | [Day 023](day023_skeleton_loading/README.md) |
| 024 | 通用确认弹窗封装 / Reusable confirmation dialog | [Day 024](day024_confirm_dialog/README.md) |
| 025 | 通用底部选择弹窗 / Reusable bottom sheet | [Day 025](day025_bottom_sheet/README.md) |

## 快速开始 / Quick start

需要 Flutter stable；Dart SDK 约束为 `>=3.3.0 <4.0.0`，不同示例的实际兼容性请以对应说明及 CI 为准。CI 当前固定使用 Flutter 3.50.2。

Install Flutter stable (Dart constraint: `>=3.3.0 <4.0.0`); check each example's notes for platform and dependency requirements. CI currently pins Flutter 3.50.2.

```bash
git clone https://github.com/HDAES/flutter-daily-plugins.git
cd flutter-daily-plugins/day021_app_button
flutter pub get
flutter analyze
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

`flutter create` 用于生成本地 Web 平台脚手架；不需要提交生成的构建产物。其他示例可从目录选择，部分原生功能需使用真机验证。

The `flutter create` command generates local Web platform scaffolding; generated build output should not be committed. Some platform-specific features require a physical device.

## 在线体验 / Live demos

[Flutter Daily 在线目录 / Flutter Daily catalog](https://hdaes.github.io/flutter-daily-plugins/)（以 GitHub Pages 实际部署为准 / subject to successful Pages deployment）。

在线目录支持主题筛选、搜索以及源码跳转。只有通过 Web 构建与浏览器检查的示例才会显示在线体验；其余示例保留源码和说明入口。

The catalog supports filtering, searching and source links. Only examples that pass the Web build and browser checks are marked as live; others remain available as source and documentation.

[Day 021 在线入口 / Day 021 demo](https://hdaes.github.io/flutter-daily-plugins/#day=021) · [Pages 构建与部署 / Pages workflow](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-pages.yml)

## 百日路线图 / Roadmap

- Day 001–020：实用技巧 / Practical patterns
- Day 021–040：UI 组件 / UI components
- Day 041–060：动画交互 / Animation and interaction
- Day 061–080：性能与 Dart / Performance and Dart
- Day 081–100：项目实战 / Applied projects

以目录中的实际发布内容为准；路线图可能根据社区反馈调整。 / The index reflects published examples; upcoming topics may evolve based on feedback.

## 云端测试与 X 分享素材 / CI and demo assets

推送 main 后自动检测有变化的日更目录；共享 CI 修改时测试全部示例。也可在 [Actions](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-content.yml) 手动运行（day 留空表示全部）。

每个日更示例先运行 flutter analyze 和 flutter test。格式报告仅作提示。若包含 capture.py，则进一步编译 Flutter Web，并通过真实 Chromium 自动化操作生成 code.png、initial.png、loading.png、preview.png、demo.gif、demo.mp4 及浏览器测试报告。post.md 为分享文案。

运行完成后，在对应 Actions run 页面底部 Artifacts 下载 `dayXXX_*-assets`（保留 30 天）。未通过测试或录制失败的运行不会标记为成功；部分报告可能仍可下载。没有 capture.py 的项目仅运行测试，适合原生平台专属主题。

On pushes to main, CI checks changed example directories; shared CI changes trigger checks across examples. A manual run can target a single day or all days. Each example runs analysis and widget tests. With a capture.py script, CI also builds Flutter Web and records real Chromium interactions, producing screenshots, GIF/MP4 demos and reports. Download the artifacts from the corresponding workflow run (retained for 30 days).

下一篇需增加独立 pubspec.yaml、lib/、test/，可选 capture.py 和 post.md。capture.py 可复用 ci/capture_utils.py。详见 [贡献指南 / contribution guide](CONTRIBUTING.md)。

## 维护与贡献 / Maintenance and contributing

本项目由 [HDAES](https://github.com/HDAES) 维护。日常工作包括维护示例、修复测试和兼容性问题、审核贡献、更新文档及维护演示站。欢迎中文或英文的问题报告和改进建议。

Maintained by [HDAES](https://github.com/HDAES). Ongoing work includes example maintenance, test and compatibility fixes, reviewing contributions, documenting changes and maintaining the demo site. Contributions in Chinese or English are welcome.

- [报告问题 / Report a bug](https://github.com/HDAES/flutter-daily-plugins/issues/new/choose)
- [贡献指南 / Contribution guide](CONTRIBUTING.md)
- [查看实际维护记录 / Commit history](https://github.com/HDAES/flutter-daily-plugins/commits/main/)

## 许可证 / License

本仓库原创代码采用 [MIT License](LICENSE)；第三方依赖及其标识、素材仍遵循各自的许可证。 / Original repository code is licensed under the [MIT License](LICENSE); third-party dependencies, marks and assets remain subject to their respective terms.

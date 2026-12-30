# Flutter Daily Plugins · Flutter 每日小技巧

100 天 Flutter 实用开发技巧，每天解决一个真实开发问题。每个示例独立组织，尽量使用 Flutter 原生 API。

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

## 运行环境

- Flutter stable，Dart 3.3 或以上（低于 4.0）。
- 每个示例目录包含独立的 `pubspec.yaml`、源码及使用说明。

## 计划

Day 001–020：实用技巧；021–040：UI 组件；041–060：动画交互；061–080：性能与 Dart；081–100：项目实战。


## 云端测试与 X 分享素材

[![Flutter CI](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-content.yml/badge.svg)](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-content.yml)

推送 main 后自动检测有变化的日更目录；共享 CI 修改时测试全部示例。也可在 [Actions](https://github.com/HDAES/flutter-daily-plugins/actions/workflows/flutter-content.yml) 手动运行（day 留空表示全部）。

每个日更示例先运行 flutter analyze 和 flutter test。格式报告仅作提示。若包含 capture.py，则进一步编译 Flutter Web，并通过真实 Chromium 自动化操作生成 code.png、initial.png、loading.png、preview.png、demo.gif、demo.mp4 及浏览器测试报告。post.md 为分享文案。

运行完成后，在对应 Actions run 页面底部 Artifacts 下载 `dayXXX_*-assets`（保留 30 天）。未通过测试或录制失败的运行不会标记为成功；部分报告可能仍可下载。没有 capture.py 的项目仅运行测试，适合原生平台专属主题。

下一篇需增加独立 pubspec.yaml、lib/、test/，可选 capture.py 和 post.md。capture.py 可复用 ci/capture_utils.py。

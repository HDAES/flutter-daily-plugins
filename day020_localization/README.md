# Day 020 · 全局国际化与多语言切换

在 MaterialApp 上集中管理 Locale，使用 ValueNotifier 与 LocalizationsDelegate，无需第三方状态管理插件。通过 flutter_localizations SDK 依赖同时本地化 Material 等内置组件。

- null 跟随系统；显式 en/es 覆盖系统语言。
- 支持英语、西班牙语；不支持的系统语言由 Flutter 默认解析规则回退到英语。
- 业务文案由 AppStrings.of(context) 读取，页面随 Localizations 自动更新。
- 语言选择只保存在内存；重启后跟随系统。生产环境建议使用 ARB + gen_l10n 和持久化设置。示例没有实现复数、RTL、日期或金额格式化。

运行：

```bash
cd day020_localization
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

自动录制使用 Chromium 西班牙语 locale 启动真实 Flutter Web，通过实际点击 English / Español / Follow system 验证模式与解析语言。Widget 测试额外覆盖系统语言变化和不支持语言回退。未进行原生真机验证。

官方文档：https://docs.flutter.dev/ui/internationalization

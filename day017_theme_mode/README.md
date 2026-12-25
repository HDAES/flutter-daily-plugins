# Day 017 · 全局主题与深色模式切换

使用 ValueNotifier<ThemeMode> 将主题偏好提升到 MaterialApp 上方，配合 theme、darkTheme 和 themeMode 统一管理整个应用的颜色。使用相同 seed 生成明暗两套 Material 3 色彩。

```dart
ValueListenableBuilder<ThemeMode>(
  valueListenable: controller,
  builder: (context, mode, _) => MaterialApp(
    theme: AppThemes.light,
    darkTheme: AppThemes.dark,
    themeMode: mode,
    home: const MyHomePage(),
  ),
)
```

- system 跟随系统明暗偏好，light/dark 强制指定模式。
- 组件使用 Theme.of(context) 获取颜色和文字样式，避免写死颜色。
- 同一个控制器管理主题；由拥有它的 State 在 dispose 中释放。
- 本示例不增加第三方依赖，仅在内存保存偏好，刷新或重启恢复 system。如需持久化，可接入 Day 015 所介绍的本地存储思路，并在启动时读取。

## 运行

```bash
cd day017_theme_mode
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

测试覆盖控制器去重通知、明暗主题、手动覆盖系统偏好、跟随系统变化及新路由的主题继承。capture.py 使用真实 Flutter Web 页面、Chromium 点击和 prefers-color-scheme 模拟系统偏好，检查 Flutter 渲染的实际主题状态并录制素材。

官方文档：https://api.flutter.dev/flutter/material/MaterialApp/themeMode.html

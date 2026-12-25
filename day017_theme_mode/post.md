Flutter 每日小技巧 · Day 017 💡

深色模式别在每个页面单独判断。

用 ValueNotifier 管理 ThemeMode，在 MaterialApp 统一配置 theme 和 darkTheme，就能实现浅色、深色、跟随系统三种模式切换。

页面通过 Theme.of(context) 获取颜色，新路由也能自动继承主题。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day017_theme_mode

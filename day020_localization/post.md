Flutter 每日小技巧 · Day 020 💡

多语言切换，不需要重启 App，也不需要每个页面自己判断语言。

在 MaterialApp 统一配置 locale、supportedLocales 和 localizationsDelegates，用 ValueNotifier 管理语言偏好。

locale 为 null 时跟随系统；业务文案通过 Localizations.of 获取，系统组件也会跟着切换。没有匹配的语言时按支持列表回退。

源码与 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day020_localization

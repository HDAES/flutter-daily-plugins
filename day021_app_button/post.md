Flutter 每日小技巧 · Day 021 💡

项目里每个页面都在重复写按钮样式、Loading 和禁用逻辑？

封装一个 AppButton，统一主按钮、次按钮、文字按钮，支持图标、全宽和加载状态。使用 Flutter 原生 Material 按钮保留主题、交互与无障碍能力，业务层只传参数。

Loading 期间禁用点击，样式统一，业务逻辑和 UI 分离。

源码与 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day021_app_button

Flutter 每日小技巧 · Day 002 💡

点击空白区域自动收起键盘，原来只需要这几行代码。

用 GestureDetector 包裹页面，再通过 FocusManager 取消当前输入框焦点。

不清空已输入的内容，也不需要第三方插件。

登录页、搜索页、表单页都能用。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day002_dismiss_keyboard

Flutter 每日小技巧 · Day 006 💡

每次弹出消息都要传 BuildContext？

给 MaterialApp 配置 scaffoldMessengerKey，就能在业务层统一调用全局消息提示。

使用浮动 SnackBar，连续提示时替换旧消息，避免堆积。

无需第三方插件，记得等待页面挂载后再调用。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day006_global_toast

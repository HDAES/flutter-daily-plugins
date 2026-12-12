Flutter 每日小技巧 · Day 004 💡

订单号、邀请码、链接，怎么实现一键复制？

Flutter 自带 Clipboard API，调用 Clipboard.setData 就能写入系统剪贴板。

记得 await 复制结果，成功后再提示用户，失败也要有反馈。

无需第三方插件。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day004_copy_clipboard

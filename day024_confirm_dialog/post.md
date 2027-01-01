Flutter 每日小技巧 · Day 024 💡

删除、退出、提交之前的二次确认，是不是每个页面都在重复写 AlertDialog？

封装一个通用确认弹窗，业务层只需要 await showConfirmDialog()。

确认返回 true，取消返回 false，点击遮罩或返回键关闭返回 null。只有 result == true 才执行操作，避免把关闭弹窗误当成确认。

异步返回后记得检查 mounted，再更新页面状态。不需要第三方依赖。

源码与 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day024_confirm_dialog

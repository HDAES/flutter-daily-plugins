Flutter 每日小技巧 · Day 001 💡

登录、支付、表单提交时，用户连续点击按钮，可能触发重复请求。

今天封装一个 AsyncActionButton：
- 请求期间自动禁用按钮
- 显示 Loading
- 成功或失败后自动恢复
- 无第三方运行时依赖

支付等关键操作仍需服务端幂等。

完整源码：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day001_prevent_duplicate_click

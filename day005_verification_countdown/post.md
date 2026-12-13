Flutter 每日小技巧 · Day 005 💡

验证码发送按钮，如何实现倒计时并防止重复发送？

用 Timer 定时刷新，通过截止时间计算剩余秒数，避免后台挂起后倒计时变慢。

倒计时期间禁用按钮，结束自动恢复，记得在 dispose 中取消 Timer。

客户端倒计时只是交互限制，服务端仍需限流。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day005_verification_countdown

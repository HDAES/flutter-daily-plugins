Flutter 每日小技巧 · Day 016 💡

App 切到后台时，轮询、动画还在跑？回到前台又忘了刷新数据？

用 AppLifecycleListener 监听生命周期：resumed 恢复业务，inactive / hidden / paused 暂停非必要工作。记得在 dispose 中释放监听器。

Web 切换标签页也能观察状态变化，但不同平台的回调不完全一样。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day016_app_lifecycle

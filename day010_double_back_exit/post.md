Flutter 每日小技巧 · Day 010 💡

Android 返回键一按就退出 App？可以给用户一次确认机会。

用 PopScope 拦截根页面返回事件，第一次提示「再按一次退出」，2 秒内第二次返回才调用 SystemNavigator.pop()。

无需第三方插件。Web Demo 只模拟退出请求，不会关闭浏览器。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day010_double_back_exit

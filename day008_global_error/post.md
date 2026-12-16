Flutter 每日小技巧 · Day 008 💡

Flutter 报错只靠 try-catch？有些异常根本捕获不到。

FlutterError.onError 处理框架异常，PlatformDispatcher.instance.onError 捕获根 isolate 的未处理异步异常。

统一交给错误上报入口，保留堆栈，别让异常悄悄消失。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day008_global_error

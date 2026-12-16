Flutter 每日小技巧 · Day 008 💡

Flutter 报错只靠 try-catch？有些异常根本捕获不到。

FlutterError.onError 处理框架异常，PlatformDispatcher.onError 处理平台回调收到的未捕获异常，runZonedGuarded 补充捕获应用 Zone 中的异步异常。

注意：Flutter binding 初始化与 runApp 放在同一个 Zone。

统一交给错误上报入口，保留堆栈，别让异常悄悄消失。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day008_global_error

# Day 008 · 全局异常处理

在应用入口统一安装 Flutter 框架和根 isolate 未捕获异常的回调，将错误对象、堆栈及来源传给同一个上报函数。

```dart
WidgetsFlutterBinding.ensureInitialized();
installGlobalErrorHandlers((error, stack, source) {
  debugPrint('[$source] $error');
  debugPrintStack(stackTrace: stack);
});
runApp(const MyApp());
```

- FlutterError.onError 捕获 Flutter 框架回调中的错误，保留默认 presentError 输出。
- PlatformDispatcher.instance.onError 处理根 isolate 未捕获错误，返回 true 表示已处理。
- 已被 try-catch 捕获的业务异常应主动上报；其他 isolate 需要独立转发。
- 上报函数应避免自身抛错、递归上报和敏感信息泄露。示例仅记录日志与计数，不接真实监控服务。
- 全局捕获不保证应用可从所有异常恢复；不要用它代替局部错误处理。
- Demo 使用 FlutterError.reportError 显式触发框架入口，并以未捕获 Future 异常演示异步路径。单元测试直接调用回调以避免破坏测试框架的错误处理。

## 运行

```bash
cd day008_global_error
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 通过真实浏览器点击按钮，检查错误计数及来源，生成截图和 GIF/MP4。

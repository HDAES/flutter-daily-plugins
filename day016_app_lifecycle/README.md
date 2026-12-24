# Day 016 · App 生命周期监听

使用 Flutter 原生 `AppLifecycleListener`，不依赖第三方插件。

```dart
final monitor = LifecycleMonitor();
monitor.addListener(() {
  if (monitor.isActive) {
    // 恢复前台轮询，或按业务需要刷新。
  } else {
    // 暂停非必要工作。
  }
});
// 页面销毁时：
monitor.dispose();
```

示例只展示业务开关状态和最近 8 次生命周期记录，不实际发起轮询。初始化读取当前状态，不将初始 resumed 计作一次返回前台。只在实际状态变化时通知；dispose 释放监听。

- resumed：可见且获得焦点。
- inactive：失去输入焦点但可能仍可见。
- hidden：所有视图不可见。
- paused：移动端暂停；Web 不保证出现。
- detached：引擎没有关联宿主视图。

平台可能跳过某些通知；进程被杀时不能依赖生命周期回调保存关键数据。inactive 不等同于进入后台。实际业务应按需要决定暂停策略。

## 运行

```bash
cd day016_app_lifecycle
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

切换真实浏览器标签页再返回，观察状态历史及 resume 计数。移动端可以切到其他 App 再返回。测试通过 Flutter binding 发送生命周期变化；capture.py 则操作真实 Chromium 标签页并检查回调历史，不手动向 Flutter 注入生命周期消息。原生 paused/detached 路径不能由 Web 录制代替真机验证。

官方文档：[AppLifecycleListener](https://api.flutter.dev/flutter/widgets/AppLifecycleListener-class.html) · [AppLifecycleState](https://api.flutter.dev/flutter/dart-ui/AppLifecycleState.html)

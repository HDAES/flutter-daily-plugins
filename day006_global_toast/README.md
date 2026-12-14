# Day 006 · 全局 Toast 消息提示

使用 MaterialApp.scaffoldMessengerKey + 浮动 SnackBar，在页面之外的业务层统一触发短消息，无需第三方依赖或逐层传递 BuildContext。

## 使用

```dart
final appToast = GlobalToast();

MaterialApp(
  scaffoldMessengerKey: appToast.messengerKey,
  home: const MyHomePage(),
);

// 在事件回调或业务异步操作完成后：
appToast.show('保存成功');
appToast.dismiss();
```

每个 MaterialApp 使用同一个实例；必须在根 Scaffold 挂载之后、非 build 阶段调用。空消息或 messenger 尚未挂载返回 false。连续提示清除旧队列并立即替换当前消息，防止堆积。默认两秒，支持指定 duration。不要把敏感信息放入提示。

这是应用内浮动 SnackBar，并非系统原生 Toast；应用切换到后台时不会作为系统通知显示。嵌套 ScaffoldMessenger、没有 Scaffold 的路由需自行处理；全局服务会清理该 messenger 的其他 SnackBar，建议由它统一管理。

## 运行

```bash
cd day006_global_toast
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

测试覆盖挂载前调用、显示行为、空文本、最新消息替换、关闭以及切换路由后的提示。云端 capture.py 点击真实 Flutter Web 界面、检查无障碍标识和消息计数并生成截图、GIF 与 MP4。Demo 使用三秒提示时长，便于录制。

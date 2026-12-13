# Day 005 · 验证码倒计时

验证码发送后进入冷却期，按钮禁用，到期恢复。核心 CountdownController 默认 60 秒，Demo 为方便观察使用 4 秒，不调用真实短信接口。

## 使用方式

```dart
final cooldown = CountdownController(seconds: 60);
// 成功发送短信后：
cooldown.start();
// 用 ListenableBuilder 或 AnimatedBuilder 监听 remaining / isRunning。
// 页面销毁时：
cooldown.dispose();
```

Timer 每 200ms 检查一次截止时间，仅在剩余秒数变化时通知 UI。使用绝对截止时间而非每秒减一，恢复运行后能补偿定时器暂停。系统时间手动调整可能影响倒计时；正式业务可以使用服务端下发的剩余冷却时间校准，并在页面恢复时刷新状态。

真实业务还需独立的发送中状态锁、错误处理、服务端限流及验证码安全校验。倒计时应在服务端确认发送成功后开始，不能代替服务端限制。

## 运行

```bash
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 会验证重复点击、截止时间计算、恢复发送、销毁后取消 Timer，并通过真实 Chromium 点击和录制生成分享素材。

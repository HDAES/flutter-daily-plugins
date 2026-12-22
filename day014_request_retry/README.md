# Day 014 · 网络请求超时与重试机制

用 Dart 自带的 `Future.timeout` 给每次请求单独计时。只有遇到 `TimeoutException` 才会重试，其他异常直接交给调用方。

## 用法

```dart
import 'request_with_retry.dart';

Future<String> loadProfile(Future<String> Function() fetchProfile) {
  return requestWithRetry(
    fetchProfile,
    timeout: const Duration(seconds: 5),
    maxRetries: 2,
  );
}
```

传入每次都会发起新请求的函数。重复返回同一个 Future 不会重新发起请求。

- 默认最多尝试 3 次，含首次请求。将 `maxRetries` 设为 0 可禁用重试。
- 退避间隔从 500 ms 开始，每次翻倍，最长 8 秒。可通过 `onRetry` 展示下一次等待时长。
- 超时只结束本次等待，原请求仍可能执行。仅对可安全重复的操作启用重试。创建订单或支付前需先处理服务端幂等与结果查询，不能仅凭超时重复提交。

## 运行与验证

```bash
cd day014_request_retry
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

演示使用本地延时模拟网络，单次超时设为 700 ms。两个按钮分别演示前两次超时、第三次成功，以及三次都超时后停止。运行期间禁用按钮。测试覆盖迟到的结果、退避时序、重试上限、异常透传和页面状态。

CI 会编译 Web 应用，由 Chromium 点击两个按钮，检查页面状态，并保存截图、GIF、MP4 和测试报告。

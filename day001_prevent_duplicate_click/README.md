# Day 001 · 防止按钮重复点击

Prevent duplicate asynchronous submissions with a reusable Flutter button.

登录、表单提交等异步操作尚未结束时，用户连续点击可能造成多次请求。使用状态锁，在请求结束之前阻止重复操作，同时展示 Loading。

## 核心思路

1. 在异步操作开始前同步设置状态锁。
2. 执行操作期间禁用按钮并显示 Loading。
3. 在 `finally` 中释放状态锁，无论成功或失败。
4. 异步完成后使用 `mounted` 避免在已销毁的组件上调用 `setState`。

## 使用方法

复制 `lib/async_action_button.dart` 到自己的项目：

```dart
AsyncActionButton(
  onPressed: () async {
    // 替换为实际业务请求。
    await Future<void>.delayed(const Duration(seconds: 2));
  },
  onError: (error, stackTrace) {
    debugPrint(error.toString());
  },
  child: const Text('提交'),
)
```

## 运行示例

```bash
cd day001_prevent_duplicate_click
flutter pub get
flutter test
```

仓库仅提供 Dart/Flutter 示例源码，没有提交平台工程文件。如需在浏览器运行，先生成 Web 工程（保留现有源码）：

```bash
flutter create --platforms=web .
flutter run -d chrome
```

也可以使用 `flutter create --platforms=android,ios .` 生成移动端工程，并选择已配置的设备运行。

Demo 模拟耗时两秒的请求，可以快速连续点击按钮，观察请求计数和 Loading 状态。

## 注意事项

- 这是执行期间的互斥锁，而非固定时间间隔的防抖或节流。
- 不同按钮实例的状态独立；如果多个入口共享同一业务操作，应将锁放在共享业务层。
- 支付、订单等关键操作必须由服务端实现幂等，不能仅依赖客户端防重复点击。
- 如果没有提供 `onError`，组件会使用 FlutterError.reportError 报告异常。

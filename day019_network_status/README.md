# Day 019 · 网络连接状态与离线提示

区分网络连接状态与真实接口可达性。原生平台使用 `connectivity_plus`，Web 使用 `package:web` 读取 `navigator.onLine` 并订阅浏览器 online/offline 事件。浏览器网络信息不等同于 Wi-Fi 或移动网络类型。

```dart
final monitor = NetworkMonitor(createNetworkSource());
monitor.addListener(() {
  final offline = monitor.value == LinkStatus.offline;
  // 按需展示离线提示，保留现有页面内容。
});
// 返回前台时：
await monitor.refresh();
// 销毁时：
monitor.dispose();
```

核心控制器可注入 NetworkSource。先订阅再查询，使用版本号防止旧查询覆盖新事件，ValueNotifier 自动去重；销毁取消订阅。查询异常时展示 unknown，不误报离线。Demo 使用静态示例内容模拟已保存数据，没有实际写入缓存或访问外部 API。

网络可用不代表可访问互联网或服务端；不要仅凭连接状态判断请求一定成功。接口仍需超时和异常处理。Web CI 使用 Chromium 网络离线模拟，触发真实浏览器事件并验证 Flutter 页面状态，不向 Flutter 注入模拟状态。原生平台真实网络切换需真机验证。

## 运行

```bash
cd day019_network_status
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

在浏览器开发者工具 Network 面板选择 Offline，再恢复 Online。原生工程需满足 connectivity_plus 的平台构建要求。

参考：[connectivity_plus](https://pub.dev/packages/connectivity_plus) · [package:web](https://pub.dev/packages/web)

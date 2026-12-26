# Day 018 · 路由参数传递与结果回调

使用 Flutter 原生 Navigator，无需额外依赖。通过构造函数传入不可变参数对象，使用有类型的 MaterialPageRoute<T> 返回结果。

```dart
final result = await chooseDelivery(
  context,
  DeliveryArgs(orderId: 'A-018', current: delivery),
);
if (!mounted) return;
if (result != null) {
  setState(() => delivery = result);
}
```

下一页使用 Navigator.of(context).pop<Delivery>(option) 确认，或不传结果返回。null 代表取消，不应覆盖现有数据。异步返回后检查 mounted，避免页面销毁后 setState。示例另有重复打开保护。

Demo 使用模拟订单和配送方式，不调用真实订单接口。确认后更新选择；再次打开时传入最新选择；取消或返回保留原值。此示例采用命令式 Navigator，不涉及深链接或 URL 路由同步。

## 运行

```bash
cd day018_route_result
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 使用既有固定 SDK 和真实 Chromium，检查参数、确认回传、重新打开与取消路径，并生成截图、GIF、MP4。Widget 测试还检查返回键与组件销毁。

官方文档：https://docs.flutter.dev/cookbook/navigation/returning-data

# Day 011 · 列表分页与加载更多

通过 ScrollController 的 extentAfter 判断剩余滚动距离，使用独立 PaginationController 防止重复请求、处理分页追加、失败重试及无更多数据。

```dart
void onScroll() {
  if (scroll.hasClients &&
      scroll.position.hasContentDimensions &&
      scroll.position.extentAfter < 160 &&
      paging.error == null) {
    unawaited(paging.loadNext());
  }
}
```

- 请求进行中直接返回；失败时保留旧列表和页码，重试同一页。
- 以服务端明确返回的 hasMore 判断是否结束，而不是假设每页固定条数。
- 组件销毁后忽略迟到的请求结果（并不取消实际网络请求）。
- 列表不足一屏时保留手动加载更多入口；失败后只允许显式重试。
- Demo 使用 26 条本地模拟数据，第二页首次故意失败，随后重试成功。无真实网络请求。
- 本例为单一顺序分页，不实现刷新、搜索切换或跨页去重；生产项目应根据 API 游标及业务 ID 扩展。

## 运行

```bash
cd day011_list_pagination
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 通过真实 Chromium 滚动列表、点击重试、验证条数与结束状态，并生成截图、GIF、MP4。使用现有 Flutter SDK 和公共录制工具。

参考：[ScrollController](https://api.flutter.dev/flutter/widgets/ScrollController-class.html)、[extentAfter](https://api.flutter.dev/flutter/widgets/ScrollMetrics/extentAfter.html)。

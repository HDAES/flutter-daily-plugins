# Day 013 · 下拉刷新与列表数据重置

用 RefreshIndicator 实现下拉刷新，AlwaysScrollableScrollPhysics 保证短列表或空列表也能拖动。onRefresh 返回真实请求 Future，等待完成后关闭指示器。

```dart
RefreshIndicator(
  onRefresh: controller.refresh,
  child: ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    itemCount: controller.items.length,
    itemBuilder: (context, index) =>
        ListTile(title: Text(controller.items[index])),
  ),
)
```

RefreshController 在刷新成功后替换第一页数据、将下一页设为 2，并用 generation 标记屏蔽刷新前已经发出的分页请求；失败保留原列表与页码。重复刷新或加载请求被忽略，销毁后不通知监听者。这个版本以页大小判断是否有更多数据：实际接口若返回 hasMore 或 cursor，应改用服务端字段。初始化只接受空列表或已加载的第一页。网络请求不会被实际取消；旧结果只是被忽略。Demo 使用本地 1100ms 模拟请求，另有桌面端 Refresh 按钮调用 RefreshIndicatorState.show()，方便鼠标操作。

## 运行

```bash
cd day013_pull_to_refresh
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

Widget 测试覆盖短列表拖动和桌面按钮，单元测试覆盖页码重置、旧请求失效、失败保护、重复请求与 dispose。浏览器录制使用真实 Chromium 触摸事件，不注入 Dart 状态。

参考：[RefreshIndicator](https://api.flutter.dev/flutter/material/RefreshIndicator-class.html)。

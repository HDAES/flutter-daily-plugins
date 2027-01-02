# Day 025 · 通用底部选择弹窗 / Reusable bottom sheet

使用 Flutter 原生 showModalBottomSheet<T> 实现通用选择器，适用于排序、筛选等单选场景。

```dart
final result = await showChoiceSheet<SortOrder>(
  context,
  title: 'Sort articles',
  choices: choices,
  selected: current,
);
if (!context.mounted || result == null) return;
// Apply result to business state.
```

- 泛型 T extends Object 确保 null 专用于取消或关闭；只有非空结果才更新选中状态。
- 当前选中项带勾；长列表可滚动，底部 SafeArea 避开系统区域。弹窗最大内容高度为屏幕的 65%，适合短选项列表；大量数据应改用懒加载列表。
- isDismissible 与 enableDrag 分别控制遮罩和下滑关闭，不等于禁止系统返回。
- 使用弹窗内部 context 调用 Navigator.pop<T>；业务层异步返回后检查 mounted。
- Demo 只展示排序选项状态，不包含真实文章排序、键盘输入或网络请求。

## Run

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 固定 Flutter 3.50.2。Widget 测试覆盖选择、取消、遮罩、返回键和长列表；Chromium 脚本验证真实点击并生成截图和视频。实际结果以对应 Actions 为准。

[Flutter API](https://api.flutter.dev/flutter/material/showModalBottomSheet.html)

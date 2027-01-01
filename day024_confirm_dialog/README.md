# Day 024 · 通用确认弹窗 / Reusable confirmation dialog

用 Flutter 原生 `showDialog<bool>` 封装删除、提交、退出等操作的二次确认，不依赖第三方库。

## 核心用法

```dart
final result = await showConfirmDialog(
  context,
  title: 'Delete draft?',
  message: 'This action cannot be undone.',
  confirmText: 'Delete',
  destructive: true,
);
if (!context.mounted || result != true) return;
// Execute the business operation here.
```

- 确认返回 `true`，显式取消返回 `false`，返回键或允许的遮罩关闭返回 `null`。
- 默认禁止点击遮罩关闭；这并不等于禁用系统返回键。仅在结果为 true 时执行业务操作。
- 通过弹窗 builder 的 context 关闭正确的路由；等待 Future 后检查 mounted。
- 标题、内容、按钮文案、危险操作配色和遮罩策略可配置。Demo 故意开启遮罩关闭以展示三种状态，不会删除真实数据。
- 弹窗不处理网络请求；异步操作的幂等性、失败重试和状态恢复由业务层处理。

## Run

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 固定 Flutter 3.50.2。Widget 测试覆盖确认、取消、遮罩关闭、默认遮罩阻止及路由返回；浏览器脚本执行真实点击并录制截图、GIF 和 MP4。以对应 Actions 实际结果为准。

[Flutter showDialog API](https://api.flutter.dev/flutter/material/showDialog.html)

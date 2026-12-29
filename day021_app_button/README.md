# Day 021 · 通用按钮组件封装

统一 Material 按钮外观与交互状态。与 Day 001 的防重复提交不同，本例专注 UI 组件 API，调用方管理 loading 状态。

```dart
AppButton(
  label: 'Save changes',
  loading: isSaving,
  loadingLabel: 'Saving…',
  icon: Icons.check,
  onPressed: save,
)
```

- primary / secondary / text 分别使用 FilledButton、OutlinedButton、TextButton，继承 Material 主题及原生交互。
- loading 时显示进度指示器并禁用点击；onPressed 为 null 时禁用。
- fullWidth 默认 true，紧凑按钮可关闭；全宽模式需有有限宽度约束。
- 统一最小高度 48，图标可选，加载文案可按业务本地化。
- 业务层负责异步执行、错误处理和防重复提交；Demo 用 1.8 秒模拟保存，不发送真实请求。

## 运行

```bash
cd day021_app_button
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

Widget 测试覆盖三种按钮、图标与回调、加载及禁用、布局、保存恢复、页面卸载。CI 中 capture.py 点击真实 Flutter Web 保存与预览按钮，验证状态变化及计数后生成素材。

官方文档：[FilledButton](https://api.flutter.dev/flutter/material/FilledButton-class.html) · [ButtonStyle](https://api.flutter.dev/flutter/material/ButtonStyle-class.html)

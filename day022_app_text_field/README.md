# Day 022 · 通用输入框组件封装

将项目常见的输入框样式、清空操作、密码显隐、禁用/只读状态统一封装在 `AppTextField`，底层使用 Flutter 原生 `TextFormField`，保留 Form 校验及主题能力。

```dart
AppTextField(
  controller: nameController,
  label: 'Display name',
  prefixIcon: Icons.person_outline,
  textInputAction: TextInputAction.next,
  validator: (value) => (value ?? '').trim().isEmpty
      ? 'Enter a display name'
      : null,
  onChanged: (value) {},
)
```

- 调用方创建和释放 controller / focusNode；组件不拥有它们。
- 普通输入框仅在有内容时显示清空按钮；清空时主动通知 onChanged 一次（controller.clear 不会触发 TextField.onChanged）。
- password: true 时优先展示显隐按钮，初始隐藏，切换时保留原文本；关闭拼写建议和自动纠正。
- readOnly / enabled: false 时不显示编辑操作；只读仍可选择普通文本。
- 单行输入。校验规则、请求、数据持久化由业务层管理；Day 009 侧重校验规则，本期侧重统一组件 API。
- 密码显隐仅是 UI 功能，不等于加密；Demo 不记录密码、不提交网络请求。

## 运行

```bash
cd day022_app_text_field
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 使用仓库共享 Web 模板和 DEMO_CAPTURE 开关。5 个 Widget 测试覆盖清空、显隐、只读/禁用、替换控制器、表单校验。capture.py 使用真实 Chromium 鼠标、键盘验证输入、清空、显隐和校验，不向 Flutter 注入状态。

官方文档：[TextFormField](https://api.flutter.dev/flutter/material/TextFormField-class.html) · [FormField.validator](https://api.flutter.dev/flutter/widgets/FormField/validator.html)

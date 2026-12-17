# Day 009 · 表单输入校验

将非空、邮箱、手机号和密码规则集中封装为 String? Function(String?)，直接交给 TextFormField.validator。返回 null 表示通过，否则返回错误提示。通过 FormState.validate() 统一校验后再提交。

```dart
final formKey = GlobalKey<FormState>();

TextFormField(validator: Validators.email);

// 提交按钮中调用
if (formKey.currentState!.validate()) {
  // 提交业务数据
}
```

将多个输入框放在同一个 Form(key: formKey) 内，GlobalKey 在 State 中创建一次。

- 非空规则会去掉首尾空白；邮箱仅检查基础格式，不验证可达性。
- 手机号为中国大陆 11 位手机号的基础格式，不校验实际号段分配。
- 密码至少 8 个 Unicode code point，保留原始字符；此规则仅用于演示，不是完整密码策略。
- 客户端校验不能替代服务端校验。Demo 不上传、保存或记录用户填写的数据。
- 不增加第三方运行时依赖，兼容现有 Flutter SDK；默认提交时校验，也可以按需要配置 autovalidateMode。

## 运行

```bash
cd day009_form_validation
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 使用真实 Chromium 点击提交按钮、输入不合法和合法内容、检查校验状态及模拟提交次数，并生成截图及 GIF/MP4。测试使用虚构示例数据。

参考：[Flutter 表单校验](https://docs.flutter.dev/cookbook/forms/validation)。

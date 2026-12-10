# Day 002 · 点击空白区域收起键盘

Dismiss the keyboard on a background tap without clearing the input.

在登录、搜索、表单等页面输入时，点击非交互区域即可取消当前输入框焦点。使用 Flutter 原生 GestureDetector 和 FocusManager，无需第三方包。

## 核心代码

```dart
GestureDetector(
  behavior: HitTestBehavior.translucent,
  onTap: () {
    FocusManager.instance.primaryFocus?.unfocus();
  },
  child: child,
)
```

将 `lib/dismiss_keyboard.dart` 复制到项目中，在 Scaffold 的 body 或需要处理背景点击的区域包裹 DismissKeyboard。

```dart
Scaffold(
  body: DismissKeyboard(
    child: YourForm(),
  ),
)
```

- translucent 允许布局范围内的空白区域参与命中测试。
- 子控件的点击识别器仍参与 Flutter 手势竞争，按钮点击不会被父组件抢走。
- unfocus 取消焦点，不会清空 TextEditingController。
- 它不是全局键盘拦截器；滚动和其他手势由对应组件处理。Web 桌面端可观察焦点变化，但没有移动端系统软键盘。实际移动端软键盘行为还取决于平台和输入法。

## 运行

```bash
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

移动端请生成对应平台工程后运行。云端 CI 自动构建 Web 并录制实际点击、输入和失焦过程。

## 测试

四个 Widget Test 覆盖：空白点击失焦并保留输入、切换输入框焦点、子按钮点击正常、无焦点时点击安全。

## 分享素材

Actions 成功后下载 day002_dismiss_keyboard-assets，包含实际浏览器截图、GIF、MP4、代码截图、测试报告及 post.md。Web 截图展示输入焦点和保留内容，不模拟手机软键盘。

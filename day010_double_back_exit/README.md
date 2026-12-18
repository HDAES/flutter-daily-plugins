# Day 010 · 双击返回退出应用

在 Android 根页面拦截系统返回：第一次提示，2 秒内再次返回才请求退出 Flutter Activity。超时后下一次返回重新计时。

核心规则由 `DoubleBackExitGate` 管理，使用 Stopwatch 的单调时间，不受系统时间调整影响；可注入时钟进行确定性测试。窗口为左闭右开，恰好 2 秒视为超时。

```dart
final gate = DoubleBackExitGate();

// 在 Android 根页面的 State 中创建一次 gate。
PopScope<Object?>(
  canPop: false,
  onPopInvokedWithResult: (didPop, result) {
    if (didPop) return;
    if (gate.registerBack()) {
      SystemNavigator.pop();
    } else {
      // 显示“再按一次退出”的提示。
    }
  },
  child: const MyHomePage(),
)
```

- 仅在 Android 根页面使用真实退出逻辑，不应拦截普通子页面返回。SystemNavigator.pop 请求关闭当前 Activity，不是强制杀死进程。
- PopScope 提前声明 canPop；onPopInvokedWithResult 是返回尝试之后的通知，不是同步拦截回调。
- Android 预测性返回手势在 canPop=false 时不会正常预览页面退出；iOS 的 Cupertino 返回手势行为不同，不应主动退出 iOS 应用。
- Demo 在 Web 和非 Android 平台上仅模拟退出请求。Try back 按钮真实触发 Navigator.maybePop，仍走 PopScope 回调；不会关闭浏览器标签页。
- 需要 Flutter 3.24+；CI 保留固定 Flutter 3.50.2 环境。

## 运行

```bash
cd day010_double_back_exit
flutter pub get
flutter test
flutter create --platforms=android,web .
flutter run -d <android-device-id>
# 或浏览器模拟
flutter run -d chrome
```

CI 检查规则、Widget 返回拦截及模拟平台通道调用。真实 Chromium 录制检查首次拦截、超时和二次返回模拟退出；没有 Android 真机或模拟器测试，不能据此宣称原生退出已验证。

参考：[PopScope](https://api.flutter.dev/flutter/widgets/PopScope-class.html) · [SystemNavigator.pop](https://api.flutter.dev/flutter/services/SystemNavigator/pop.html)

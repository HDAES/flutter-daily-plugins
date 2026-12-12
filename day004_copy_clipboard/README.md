# Day 004 · 一键复制文本与剪贴板

Copy text with Flutter's built-in Clipboard API. 适用于订单号、邀请码、链接等场景，无第三方运行时依赖。

## 核心用法

```dart
import 'package:flutter/services.dart';

await Clipboard.setData(ClipboardData(text: 'FLUTTER-004'));
```

本示例将复制封装为 ClipboardCopyButton，处理重复操作、异常、空字符串和组件销毁后的异步回调。仅在写入成功后显示成功提示。

```dart
ClipboardCopyButton(text: 'FLUTTER-004')
```

组件需要 MaterialApp / ScaffoldMessenger 环境。Web 剪贴板依赖浏览器安全上下文（HTTPS 或 localhost）、用户操作和浏览器权限，不保证所有浏览器配置均允许写入。不要主动读取用户剪贴板或在用户无意时写入敏感信息。

## 运行与测试

```bash
cd day004_copy_clipboard
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

测试覆盖精确文本写入、平台异常反馈、空字符串禁用、重复点击及销毁后完成。Widget Test 使用模拟平台通道；CI 浏览器脚本在隔离 Chromium 上真实点击并读取剪贴板以核对结果，先写入测试哨兵值再核实复制值，避免误判。

## 素材

GitHub Actions 自动编译 Web 并生成代码截图、应用截图、GIF、MP4 和浏览器测试报告。运行成功后在对应 run 的 Artifacts 下载。

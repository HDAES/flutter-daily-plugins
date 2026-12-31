# Day 023 · 骨架屏加载效果 / Skeleton loading

使用 Flutter 原生 AnimationController、AnimatedBuilder 和 ShaderMask 封装加载占位，整个列表只用一套动画，无第三方依赖。骨架占位与真实卡片保持相同外部尺寸，减少加载结束后的布局跳动。

```dart
SkeletonLoader(
  loading: isLoading,
  placeholder: const SkeletonBlock(width: 160, height: 24),
  child: const Text('Real content'),
)
```

- 调用方控制 loading，提供与真实布局对应的占位结构。
- 加载时隐藏真实内容，忽略占位交互；无障碍读屏只提示加载状态。
- 使用主题色，响应系统减少动画设置；加载完成移除动画并释放控制器。
- Widget 测试中无限循环动画运行时用 pump 推进帧，不用 pumpAndSettle。
- 空数据、错误状态、超时与取消仍由业务层处理。示例手动切换状态，不模拟真实网络延迟。
- ShaderMask 有合成成本；长列表仍应使用懒加载并仅对可见区域使用动画。

## 运行 / Run

```bash
cd day023_skeleton_loading
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

三个 Widget 测试验证动画、减少动态效果、布局保持与回收。capture.py 真实 Chromium 点击两次加载与恢复，并验证内容语义节点移除和恢复。

参考：[ShaderMask](https://api.flutter.dev/flutter/widgets/ShaderMask-class.html) · [AnimationController](https://api.flutter.dev/flutter/animation/AnimationController-class.html)

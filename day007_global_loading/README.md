# Day 007 · 全局 Loading 加载弹窗

将 `LoadingOverlay` 放在 MaterialApp.builder 中，使用同一个 `GlobalLoading` 实例包装异步请求，无需在各页面手动打开或关闭 Dialog。

```dart
final loading = GlobalLoading();

MaterialApp(
  builder: (context, child) =>
      LoadingOverlay(controller: loading, child: child!),
  home: const HomePage(),
);

// 在异步业务中：
final result = await loading.run(() => repository.fetchData());
```

- 引用计数支持并行请求；最后一个请求完成才关闭遮罩。
- finally 保证成功或异常都会释放计数；异常仍向调用者传播。
- ModalBarrier 阻止遮罩下的指针操作；不替代业务层幂等、系统返回键控制或网络超时。
- 应用生命周期共享同一控制器；所有请求结束且监听组件卸载后再 dispose。
- Demo 模拟两秒请求，分别演示成功与失败，不访问真实接口。

## 运行

```bash
cd day007_global_loading
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 使用真实 Chromium 验证遮罩、重复点击、成功与异常恢复并生成截图、GIF 和 MP4。

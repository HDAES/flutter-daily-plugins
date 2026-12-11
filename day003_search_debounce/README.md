# Day 003 · 搜索输入框防抖 / Debounced search

搜索框每输入一个字符就调用接口，会造成不必要的请求。使用 Dart Timer 实现 trailing-edge debounce：每次输入取消上次计时，只在停止输入后执行最新操作。

## 使用

```dart
final debounce = Debouncer();

void onChanged(String value) {
  final query = value.trim();
  if (query.isEmpty) {
    debounce.cancel();
    return;
  }
  debounce.run(() => search(query));
}

@override
void dispose() {
  debounce.dispose();
  super.dispose();
}
```

Debouncer 默认等待 500ms，可通过 delay 配置。Demo 为了更清楚展示过程，使用 800ms。页面显示输入次数和模拟请求次数；不会访问真实 API。

防抖只能取消尚未启动的回调，不能取消已发出的网络请求。真实异步搜索还需要请求序号、取消令牌或 switchMap 等机制避免旧响应覆盖新结果；页面销毁时也要保护异步状态更新。

## 运行

```bash
cd day003_search_debounce
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

云端 Actions 自动测试，并用 Chromium 真实输入、核对请求次数和最后搜索词，生成 PNG、GIF、MP4。素材在对应 Actions run 的 Artifacts 中下载。

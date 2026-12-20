# Day 012 · 空数据与异常状态封装

将异步列表统一为 loading、empty、error、data 四种互斥状态，避免每个页面重复写判断。AsyncListView<T> 接收 Future<List<T>>、itemBuilder 和 onRetry。

```dart
AsyncListView<String>(
  future: _future,
  onRetry: () {
    final next = fetchItems();
    setState(() {
      _future = next;
    });
  },
  itemBuilder: (context, item) => ListTile(title: Text(item)),
)
```

`setState` 的回调要同步执行。用代码块赋值，避免箭头函数把赋值表达式的 Future 返回给 `setState`。

在 initState 中创建首次 Future，重试或刷新时显式替换它。不要在 build 中创建 Future，否则父组件重建可能重新发起请求。等待期间优先显示 loading，避免旧 snapshot 的结果覆盖新请求；FutureBuilder 忽略已经被替换的 Future 的回调，但不会取消实际网络请求。失败展示通用文案，不暴露异常细节。当前示例采用整页加载状态，不保留旧列表；局部刷新及缓存可自行扩展。

Demo 用 900ms 本地 Future 模拟接口，支持空列表、失败、重试成功、加载数据。不联网。

## 运行

```bash
cd day012_empty_error_state
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

CI 真实浏览器点击验证四种状态及重试，生成截图、GIF、MP4。Widget 测试覆盖异步状态切换和旧 Future 结果忽略。

参考：[FutureBuilder](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html)。

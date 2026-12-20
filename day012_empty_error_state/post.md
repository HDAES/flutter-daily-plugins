Flutter 每日小技巧 · Day 012 💡

接口返回空列表、加载失败、正在请求，别再用一堆 if-else 散落在页面里。

封装一个 AsyncListView，统一处理 Loading、Empty、Error、Data 四种状态，失败时支持重试。

FutureBuilder 的 Future 在 initState 或事件回调中创建，别在 build 里反复请求。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day012_empty_error_state

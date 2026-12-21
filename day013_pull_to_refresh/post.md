Flutter 每日小技巧 · Day 013 💡

下拉刷新不是简单地清空列表再请求一次。

RefreshIndicator 配合 AlwaysScrollableScrollPhysics，列表为空也能刷新。刷新成功后替换数据、重置页码，并通过请求版本号丢弃刷新前发出的分页结果。

刷新失败保留旧数据，避免页面突然变空。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day013_pull_to_refresh

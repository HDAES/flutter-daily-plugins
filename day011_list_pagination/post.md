Flutter 每日小技巧 · Day 011 💡

列表滑到底就请求下一页？小心重复请求、失败跳页和数据重复追加。

用 ScrollController.position.extentAfter 提前触发加载，再通过 isLoading + hasMore 控制请求。失败不增加页码，保留旧数据，重试当前页。

无需第三方插件，Demo 包含加载、失败重试和无更多数据。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day011_list_pagination

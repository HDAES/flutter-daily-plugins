Flutter 每日小技巧 · Day 025 💡

排序、筛选、选择支付方式，总不能每个页面都重新写一套 BottomSheet 吧？

用 showModalBottomSheet<T> 封装通用选择弹窗，业务层 await 就能拿到选中的类型化结果；取消、点击遮罩或返回键关闭时返回 null，不改原来的状态。

顺手处理长列表滚动、底部安全区和当前选中项，不依赖第三方库。

异步返回后别忘了检查 mounted。

源码与 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day025_bottom_sheet

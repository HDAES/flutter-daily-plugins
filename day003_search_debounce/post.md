Flutter 每日小技巧 · Day 003 💡

搜索框每输入一个字母就请求一次接口？

用 Dart Timer 做防抖：连续输入时取消上一次计时，停下来才执行最后一次搜索。

输入 Flutter 的 7 个字母，演示中只触发 1 次模拟 API 请求。

无需第三方插件，记得在 dispose 中取消 Timer。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day003_search_debounce

Flutter 每日小技巧 · Day 014 💡

请求超时了，立刻再发一次？如果服务端正忙，不妨给它一点喘息时间。

今天封装了 requestWithRetry：首次超时等 500ms，第二次等 1 秒，第三次仍超时就停。其他异常直接抛出。

注意，Future.timeout 只是不再等待，原请求可能还在执行。下单、支付可别盲目重试。

源码与演示：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day014_request_retry

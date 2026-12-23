Flutter 每日小技巧 · Day 015 💡

接口数据存到本地就完事了？别忘了缓存也会过期。

用 SharedPreferencesAsync 保存 JSON，把数据和 expiresAt 放在同一个记录中。读取时检查有效期，未命中或过期就重新请求，避免一直使用旧数据。

Demo 演示保存、重载页面后命中、模拟过期与清除缓存。普通缓存可以这么做，密码和 Token 别这样存。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day015_local_cache

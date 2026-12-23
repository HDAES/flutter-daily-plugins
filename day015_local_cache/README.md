# Day 015 · 本地数据缓存封装

用 SharedPreferencesAsync 保存小型、非敏感的字符串缓存（也可传入序列化后的业务 JSON）。将 value 和 expiresAt 放在同一条 JSON 记录中，避免数据与过期时间分别写入产生的不一致。读取时检查 TTL，缺失、过期或 JSON 格式错误均返回 null。存储 API 自身的错误向调用方传播，避免把存储故障误判为正常未命中。

```dart
final cache = TtlCache(PreferencesStore());
await cache.write('profile.v1', '{"name":"Demo"}',
    const Duration(minutes: 5));
final cached = await cache.read('profile.v1');
// cached == null 时由业务层重新获取数据。
await cache.clear('profile.v1');
```

过期读取不主动删除，以免并发读取误删刚写入的新记录；过期记录可被覆盖或显式清除。本示例不包含自动淘汰、跨进程事务、请求合并、时钟回拨保护或加密。TTL 使用系统墙钟。SharedPreferencesAsync 读取平台存储，Web 使用 LocalStorage，不保证关键数据持久化，不适合密码、Token 或订单等重要数据。使用带业务/用户范围的 key；退出登录时按需清除相关 key。

本 Demo 使用一个独立 key，保存后重新加载页面仍可读取；TTL 为 60 秒，“Simulate +61s & read” 只为一次读取注入模拟时间，不修改系统时间或存储。清除后刷新页面仍然未命中。Widget/单元测试使用内存注入，浏览器测试使用真实插件存储。

## 运行

```bash
cd day015_local_cache
flutter pub get
flutter test
flutter create --platforms=web .
flutter run -d chrome
```

本例固定 shared_preferences 2.5.6，要求 Flutter >=3.41 / Dart >=3.11，与仓库固定 CI SDK 兼容；其他示例及 CI 不变。CI 使用 Chromium 验证实际页面交互与重载持久性，生成 code.png、preview.png、状态截图、GIF 和 MP4。

参考：https://pub.dev/packages/shared_preferences

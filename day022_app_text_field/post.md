Flutter 每日小技巧 · Day 022 💡

每个页面都在重复写输入框、清空按钮和密码显隐？

封装一个 AppTextField，统一样式、图标、清空、密码显隐、只读和禁用状态，底层用原生 TextFormField，校验规则留给业务层。

注意：controller.clear() 不会自动触发 onChanged，需要主动通知。controller 由调用方管理和释放。

源码与 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day022_app_text_field

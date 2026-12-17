Flutter 每日小技巧 · Day 009 💡

表单里每个输入框都重复写校验逻辑？

把非空、邮箱、手机号、密码规则封装成统一的 Validators，直接传给 TextFormField.validator。

用 FormState.validate() 一次校验所有字段，全部通过才提交。

无需第三方插件，服务端仍要独立校验。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day009_form_validation

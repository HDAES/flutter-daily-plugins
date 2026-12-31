Flutter 每日小技巧 · Day 023 💡

列表加载时别总是一个转圈。骨架屏先占好真实内容的位置，数据回来后直接替换，减少页面跳动。

用 AnimationController + ShaderMask 封装通用 SkeletonLoader：一组占位共享动画，加载结束自动释放，系统关闭动画时展示静态骨架。

不需要第三方依赖。加载、空数据和请求失败仍应分别处理。

源码与 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day023_skeleton_loading

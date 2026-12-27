Flutter 每日小技巧 · Day 019 💡

连上 Wi-Fi 就代表能访问互联网？不一定。

用 connectivity_plus 监听原生网络状态，Web 监听浏览器 online/offline 事件。断网时展示提示、保留页面内容，恢复连接后自动移除提示。

网络可用不等于接口可达，请求仍需处理超时和异常。记得取消订阅，返回前台时重新检查。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day019_network_status

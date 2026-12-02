import 'package:flutter/material.dart';

class CacheManagementPageUI extends StatelessWidget {
  const CacheManagementPageUI({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('音频缓存与容量管理 (WebDAV & LRU)')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const ListTile(
            leading: Icon(Icons.storage, color: Colors.blue),
            title: Text('智能离线缓存 (Stream Cache)'),
            subtitle: Text('已占用: 420 MB / 上限: 2.0 GB (LRU 自动清理)'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_sweep, color: Colors.red),
            title: const Text('清空所有音频缓存'),
            subtitle: const Text('释放本地存储空间'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('所有离线音频缓存已清空')),
              );
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.cloud_sync, color: Colors.green),
            title: Text('WebDAV 私有云同步配置'),
            subtitle: Text('自动备份播放历史、收藏夹与歌单'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                const TextField(
                  decoration: InputDecoration(labelText: 'WebDAV Server URL', hintText: 'https://dav.jianguoyun.com/dav/'),
                ),
                const SizedBox(height: 8),
                const TextField(
                  decoration: InputDecoration(labelText: 'Username / Account'),
                ),
                const SizedBox(height: 8),
                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(labelText: 'Password / App Token'),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.sync),
                  label: const Text('立即执行云端备份与恢复'),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('WebDAV 云端同步备份已成功执行')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

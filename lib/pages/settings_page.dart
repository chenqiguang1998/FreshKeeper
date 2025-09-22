import 'package:flutter/material.dart';
import '../services/migration_service.dart';
import 'reminder_settings_page.dart';
import 'data_management_page.dart';
import 'tflite_demo.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          ListTile(
            title: Text('提醒设置'), 
            subtitle: Text('多级提醒/免打扰'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReminderSettingsPage())),
          ),
          ListTile(
            title: Text('数据管理'), 
            subtitle: Text('备份/恢复 CSV'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DataManagementPage())),
          ),
          ListTile(title: Text('迁移：Hive -> Realm'), onTap: () async {
            await migrateHiveToRealm();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('迁移触发（请查看日志）')));
          }),
        ListTile(title: Text('生鲜识别 Demo'), onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => TFLiteDemoPage()));
        }),
        ],
      ),
    );
  }
}
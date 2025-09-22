import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:realm/realm.dart';
import '../models/item_model.dart';

class DataManagementPage extends StatefulWidget {
  const DataManagementPage({Key? key}) : super(key: key);

  @override
  State<DataManagementPage> createState() => _DataManagementPageState();
}

class _DataManagementPageState extends State<DataManagementPage> {
  bool _isExporting = false;
  bool _isImporting = false;

  Future<void> _exportData() async {
    setState(() => _isExporting = true);
    
    try {
      // 请求存储权限
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('需要存储权限才能导出数据')),
        );
        return;
      }

      // 获取 Realm 实例
      final config = Configuration.local([ItemModel.schema]);
      final realm = Realm(config);

      // 获取所有物品数据
      final items = realm.all<ItemModel>();
      
      // 转换为 CSV 格式
      final csvData = StringBuffer('名称,保质期至,添加时间,分类,备注\n');
      for (final item in items) {
        csvData.write('"${item.name}",');
        csvData.write('"${item.expireAt.toIso8601String()}",');
        csvData.write('"${item.addedAt.toIso8601String()}",');
        csvData.write('"${item.type}",');
        csvData.write('"${item.note?.replaceAll('"', '""') ?? ''}"\n');
      }

      // 保存到文件
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/items_backup_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csvData.toString(), flush: true);

      // 分享文件
      await Share.shareXFiles([XFile(file.path)], text: '保质期管理数据备份');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('数据导出成功')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导出失败: $e')),
      );
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _importData() async {
    setState(() => _isImporting = true);
    
    try {
      // TODO: 实现 CSV 文件导入功能
      // 这里需要添加文件选择器来选取 CSV 文件
      // 然后解析 CSV 并导入到 Realm 数据库
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('导入功能开发中')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导入失败: $e')),
      );
    } finally {
      setState(() => _isImporting = false);
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除所有数据吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final config = Configuration.local([ItemModel.schema]);
        final realm = Realm(config);
        
        realm.write(() {
          realm.deleteAll<ItemModel>();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('所有数据已清除')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('清除失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('数据管理')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isExporting ? null : _exportData,
              child: _isExporting 
                  ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 8),
                      Text('导出中...')
                    ])
                  : const Text('导出数据到 CSV'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isImporting ? null : _importData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
              ),
              child: _isImporting 
                  ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 8),
                      Text('导入中...')
                    ])
                  : const Text('从 CSV 导入数据'),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _clearAllData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('清除所有数据'),
            ),
            const SizedBox(height: 8),
            const Text(
              '警告：此操作将删除所有物品数据，不可恢复！',
              style: TextStyle(color: Colors.red, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
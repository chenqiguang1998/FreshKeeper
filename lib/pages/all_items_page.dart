import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'camera_add_page.dart';
import 'add_item_dialog.dart';
import 'qr_scan_page.dart';
import '../providers/item_provider.dart';
// Make sure the following import is correct and the file exists.
// If AddItemDialog is in a different path, update the import accordingly.

class AllItemsPage extends StatelessWidget{ const AllItemsPage({Key? key}) : super(key: key);
  @override Widget build(BuildContext c){ 
    final itemProvider = Provider.of<ItemProvider>(c);
    
    return Scaffold(
      appBar: AppBar(title: const Text('全部物品')), 
      body: itemProvider.items.isEmpty
          ? const Center(child: Text('暂无物品'))
          : ListView.builder(
              itemCount: itemProvider.items.length,
              itemBuilder: (context, index) {
                final item = itemProvider.items[index];
                return ListTile(
                  title: Text(item['name']),
                  subtitle: Text('分类: ${item['type']}'),
                  trailing: Text('保质期至: ${item['expireAt']}'),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 显示添加选项菜单
          showModalBottomSheet(
            context: c,
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.camera),
                  title: Text('拍照添加'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CameraAddPage()),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.qr_code_scanner),
                  title: Text('扫描添加'),
                  onTap: () async {
                    Navigator.pop(context);
                    final result = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(builder: (context) => QRScanPage()),
                    );
                    if (result != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('扫描结果: \$result')),
                      );
                      // TODO: 根据扫描结果自动填充添加物品表单
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('手动输入'),
                  onTap: () {
                    Navigator.pop(context);
                    showDialog(
                      context: context,
                      builder: (context) => AddItemDialog(),
                    );
                  },
                ),
              ],
            ),
          );
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  } 
}
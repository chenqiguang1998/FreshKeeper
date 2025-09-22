import 'package:flutter/material.dart';
import 'reminder_page.dart';
import 'all_items_page.dart';
import 'expired_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final _pages = [const ReminderPage(), const AllItemsPage(), const ExpiredPage(), const SettingsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i)=>setState(()=>_index=i),
        selectedItemColor: Colors.green, // 选中项颜色
        unselectedItemColor: Colors.black, // 未选中项颜色改为黑色
        backgroundColor: Colors.white, // 背景颜色
        selectedLabelStyle: TextStyle(fontFamily: '黑体', fontWeight: FontWeight.bold), // 选中项黑体加粗
        unselectedLabelStyle: TextStyle(fontFamily: '黑体', color: Colors.black), // 未选中项黑体黑色
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.notification_important), label: '临期提醒'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: '全部物品'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: '已过期'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: '设置'),
        ],
      ),
    );
  }
}
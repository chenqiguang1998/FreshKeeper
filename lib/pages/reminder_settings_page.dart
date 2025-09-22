import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReminderSettingsPage extends StatefulWidget {
  const ReminderSettingsPage({Key? key}) : super(key: key);

  @override
  State<ReminderSettingsPage> createState() => _ReminderSettingsPageState();
}

class _ReminderSettingsPageState extends State<ReminderSettingsPage> {
  bool _remindHalf = true;
  bool _remindTwoThirds = true;
  bool _remind7 = true;
  bool _remind1 = true;
  bool _remindMorning = true;
  int _dndStart = 22;
  int _dndEnd = 7;
  int _morningHour = 8;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _remindHalf = prefs.getBool('remindHalf') ?? true;
      _remindTwoThirds = prefs.getBool('remindTwoThirds') ?? true;
      _remind7 = prefs.getBool('remind7') ?? true;
      _remind1 = prefs.getBool('remind1') ?? true;
      _remindMorning = prefs.getBool('remindMorning') ?? true;
      _dndStart = prefs.getInt('dndStart') ?? 22;
      _dndEnd = prefs.getInt('dndEnd') ?? 7;
      _morningHour = prefs.getInt('morningHour') ?? 8;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remindHalf', _remindHalf);
    await prefs.setBool('remindTwoThirds', _remindTwoThirds);
    await prefs.setBool('remind7', _remind7);
    await prefs.setBool('remind1', _remind1);
    await prefs.setBool('remindMorning', _remindMorning);
    await prefs.setInt('dndStart', _dndStart);
    await prefs.setInt('dndEnd', _dndEnd);
    await prefs.setInt('morningHour', _morningHour);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('设置已保存')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('提醒设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('多级提醒设置', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('过半提醒'),
            subtitle: const Text('物品保质期过半时提醒'),
            value: _remindHalf,
            onChanged: (value) => setState(() => _remindHalf = value),
          ),
          SwitchListTile(
            title: const Text('三分之二提醒'),
            subtitle: const Text('物品保质期剩余1/3时提醒'),
            value: _remindTwoThirds,
            onChanged: (value) => setState(() => _remindTwoThirds = value),
          ),
          SwitchListTile(
            title: const Text('7天提醒'),
            subtitle: const Text('物品即将过期7天前提醒'),
            value: _remind7,
            onChanged: (value) => setState(() => _remind7 = value),
          ),
          SwitchListTile(
            title: const Text('1天提醒'),
            subtitle: const Text('物品即将过期1天前提醒'),
            value: _remind1,
            onChanged: (value) => setState(() => _remind1 = value),
          ),
          SwitchListTile(
            title: const Text('早晨提醒'),
            subtitle: const Text('每天早晨发送提醒汇总'),
            value: _remindMorning,
            onChanged: (value) => setState(() => _remindMorning = value),
          ),
          
          const SizedBox(height: 24),
          const Text('免打扰设置', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('免打扰开始时间'),
            subtitle: Text('$_dndStart:00'),
            trailing: DropdownButton<int>(
              value: _dndStart,
              items: List.generate(24, (index) => index)
                  .map((hour) => DropdownMenuItem(value: hour, child: Text('$hour:00')))
                  .toList(),
              onChanged: (value) => setState(() => _dndStart = value!),
            ),
          ),
          ListTile(
            title: const Text('免打扰结束时间'),
            subtitle: Text('$_dndEnd:00'),
            trailing: DropdownButton<int>(
              value: _dndEnd,
              items: List.generate(24, (index) => index)
                  .map((hour) => DropdownMenuItem(value: hour, child: Text('$hour:00')))
                  .toList(),
              onChanged: (value) => setState(() => _dndEnd = value!),
            ),
          ),
          ListTile(
            title: const Text('早晨提醒时间'),
            subtitle: Text('$_morningHour:00'),
            trailing: DropdownButton<int>(
              value: _morningHour,
              items: List.generate(24, (index) => index)
                  .map((hour) => DropdownMenuItem(value: hour, child: Text('$hour:00')))
                  .toList(),
              onChanged: (value) => setState(() => _morningHour = value!),
            ),
          ),
          
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _saveSettings,
            child: const Text('保存设置'),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

class ReminderPage extends StatelessWidget{ const ReminderPage({Key? key}) : super(key: key);
  @override Widget build(BuildContext c){ return Scaffold(appBar: AppBar(title: const Text('临期提醒')), body: Center(child: Text('临期提醒列表（按临期从近到远排序）')));} }

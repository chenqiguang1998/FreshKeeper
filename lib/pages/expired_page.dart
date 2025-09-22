import 'package:flutter/material.dart';

class ExpiredPage extends StatelessWidget{ const ExpiredPage({Key? key}) : super(key: key);
  @override Widget build(BuildContext c){ return Scaffold(appBar: AppBar(title: const Text('已过期')), body: Center(child: Text('已过期物品（自动保留30天）')));} }

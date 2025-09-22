import 'package:flutter/material.dart';
import 'package:realm/realm.dart';
import '../models/item_model.dart';
import '../services/service_factory.dart';

class ItemProvider extends ChangeNotifier {
  List<Map<String,dynamic>> items = [];

  ItemProvider() {
    _loadItems();
  }

  void _loadItems() async {
    try {
      final allItems = await RepositoryFactory.itemRepo.all();
      items = allItems;
      notifyListeners();
    } catch (e) {
      print('加载物品失败: $e');
    }
  }

  void addItem(Map<String,dynamic> item){
    items.add(item);
    notifyListeners();
  }

  void removeItem(String id){
    items.removeWhere((e) => e['id']==id);
    notifyListeners();
  }
}
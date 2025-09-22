import 'package:realm/realm.dart';

import '../models/item_model.dart';

abstract class ItemRepository {
  Future<void> add(ItemModel item);
  Future<List<Map<String,dynamic>>> all();
}

class RealmItemRepository implements ItemRepository {
  final Realm realm;
  RealmItemRepository(this.realm);

  @override
  Future<void> add(ItemModel item) async {
    // TODO: write to realm
  }

  @override
  Future<List<Map<String, dynamic>>> all() async {
    return [];
  }
}
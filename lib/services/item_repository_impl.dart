import 'package:realm/realm.dart';
import 'item_repository.dart';
import '../models/item_model.dart';
// Remove this line: import '../models/item_model.g.dart';

class RealmItemRepository implements ItemRepository {
  final Realm realm;
  RealmItemRepository(this.realm);

  @override
  Future<void> add(ItemModel item) async {
    // Add ItemModel object directly to Realm
    try {
      realm.write(() {
        realm.add(item);
      });
    } catch (e) {
      // bubble up or log
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> all() async {
    final results = realm.all<ItemModel>();
    return results.map((r) => {
      'id': r.id,
      'name': r.name,
      'addedAt': r.addedAt.toIso8601String(),
      'expireAt': r.expireAt.toIso8601String(),
      'storage': r.storage,
      'type': r.type,
      'note': r.note,
    }).toList();
  }
}
import 'package:hive/hive.dart';
import 'package:realm/realm.dart';
import '../models/item_model.dart';

Future<void> migrateHiveToRealm() async {
  final box = await Hive.openBox('items_box');
  final config = Configuration.local([ItemModel.schema]);
  final realm = Realm(config);

  for (final v in box.values) {
    final map = Map<String, dynamic>.from(v);
    try {
      realm.write(() {
        realm.add(ItemModel(map['id'], map['name'], DateTime.parse(map['addedAt']), DateTime.parse(map['expireAt']), map['storage'] ?? '常温', map['type'] ?? '其它', note: map['note']));
      });
    } catch (e) {
      // ignore and continue
    }
  }
}
import 'package:realm/realm.dart';

part 'item_model.realm.dart';

@RealmModel()
class _ItemModel {
  @PrimaryKey()
  late String id;
  late String name;
  late DateTime addedAt;
  late DateTime expireAt;
  late String storage;
  late String type;
  String? note;
}
import 'package:realm/realm.dart';

part 'realm_models.realm.dart';

@RealmModel()
class _Item {
  @PrimaryKey()
  late String id;
  late String name;
  late DateTime addedAt;
  late DateTime expireAt;
  late String storage;
  late String type;
  String? note;
}
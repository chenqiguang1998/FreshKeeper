// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_model.dart';

// **************************************************************************
// RealmObjectGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
class ItemModel extends _ItemModel
    with RealmEntity, RealmObjectBase, RealmObject {
  ItemModel(
    String id,
    String name,
    DateTime addedAt,
    DateTime expireAt,
    String storage,
    String type, {
    String? note,
  }) {
    RealmObjectBase.set(this, 'id', id);
    RealmObjectBase.set(this, 'name', name);
    RealmObjectBase.set(this, 'addedAt', addedAt);
    RealmObjectBase.set(this, 'expireAt', expireAt);
    RealmObjectBase.set(this, 'storage', storage);
    RealmObjectBase.set(this, 'type', type);
    RealmObjectBase.set(this, 'note', note);
  }

  ItemModel._();

  @override
  String get id => RealmObjectBase.get<String>(this, 'id') as String;
  @override
  set id(String value) => RealmObjectBase.set(this, 'id', value);

  @override
  String get name => RealmObjectBase.get<String>(this, 'name') as String;
  @override
  set name(String value) => RealmObjectBase.set(this, 'name', value);

  @override
  DateTime get addedAt =>
      RealmObjectBase.get<DateTime>(this, 'addedAt') as DateTime;
  @override
  set addedAt(DateTime value) => RealmObjectBase.set(this, 'addedAt', value);

  @override
  DateTime get expireAt =>
      RealmObjectBase.get<DateTime>(this, 'expireAt') as DateTime;
  @override
  set expireAt(DateTime value) => RealmObjectBase.set(this, 'expireAt', value);

  @override
  String get storage => RealmObjectBase.get<String>(this, 'storage') as String;
  @override
  set storage(String value) => RealmObjectBase.set(this, 'storage', value);

  @override
  String get type => RealmObjectBase.get<String>(this, 'type') as String;
  @override
  set type(String value) => RealmObjectBase.set(this, 'type', value);

  @override
  String? get note => RealmObjectBase.get<String>(this, 'note') as String?;
  @override
  set note(String? value) => RealmObjectBase.set(this, 'note', value);

  @override
  Stream<RealmObjectChanges<ItemModel>> get changes =>
      RealmObjectBase.getChanges<ItemModel>(this);

  @override
  Stream<RealmObjectChanges<ItemModel>> changesFor([List<String>? keyPaths]) =>
      RealmObjectBase.getChangesFor<ItemModel>(this, keyPaths);

  @override
  ItemModel freeze() => RealmObjectBase.freezeObject<ItemModel>(this);

  EJsonValue toEJson() {
    return <String, dynamic>{
      'id': id.toEJson(),
      'name': name.toEJson(),
      'addedAt': addedAt.toEJson(),
      'expireAt': expireAt.toEJson(),
      'storage': storage.toEJson(),
      'type': type.toEJson(),
      'note': note.toEJson(),
    };
  }

  static EJsonValue _toEJson(ItemModel value) => value.toEJson();
  static ItemModel _fromEJson(EJsonValue ejson) {
    if (ejson is! Map<String, dynamic>) return raiseInvalidEJson(ejson);
    return switch (ejson) {
      {
        'id': EJsonValue id,
        'name': EJsonValue name,
        'addedAt': EJsonValue addedAt,
        'expireAt': EJsonValue expireAt,
        'storage': EJsonValue storage,
        'type': EJsonValue type,
      } =>
        ItemModel(
          fromEJson(id),
          fromEJson(name),
          fromEJson(addedAt),
          fromEJson(expireAt),
          fromEJson(storage),
          fromEJson(type),
          note: fromEJson(ejson['note']),
        ),
      _ => raiseInvalidEJson(ejson),
    };
  }

  static final schema = () {
    RealmObjectBase.registerFactory(ItemModel._);
    register(_toEJson, _fromEJson);
    return const SchemaObject(ObjectType.realmObject, ItemModel, 'ItemModel', [
      SchemaProperty('id', RealmPropertyType.string, primaryKey: true),
      SchemaProperty('name', RealmPropertyType.string),
      SchemaProperty('addedAt', RealmPropertyType.timestamp),
      SchemaProperty('expireAt', RealmPropertyType.timestamp),
      SchemaProperty('storage', RealmPropertyType.string),
      SchemaProperty('type', RealmPropertyType.string),
      SchemaProperty('note', RealmPropertyType.string, optional: true),
    ]);
  }();

  @override
  SchemaObject get objectSchema => RealmObjectBase.getSchema(this) ?? schema;
}

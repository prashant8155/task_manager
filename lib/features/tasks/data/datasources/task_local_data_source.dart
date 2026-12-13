import 'package:hive_ce/hive.dart';

abstract interface class TaskLocalDataSource {
  List<Map<dynamic, dynamic>> readAll();
  Future<void> write(String id, Map<String, dynamic> data);
  Future<void> delete(String id);
}

class HiveTaskLocalDataSource implements TaskLocalDataSource {
  const HiveTaskLocalDataSource(this._box);

  final Box<dynamic> _box;

  @override
  List<Map<dynamic, dynamic>> readAll() =>
      _box.values.map((value) => value as Map<dynamic, dynamic>).toList();

  @override
  Future<void> write(String id, Map<String, dynamic> data) =>
      _box.put(id, data);

  @override
  Future<void> delete(String id) => _box.delete(id);
}

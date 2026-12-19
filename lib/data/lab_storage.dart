import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'db_provider.dart';

class LabStorage {
  final DBProvider database;
  LabStorage(DatabaseFactory factory, {String? path})
    : database = DBProvider(factory, path: path);

  Future<List<String>> draft() async =>
      (await SharedPreferences.getInstance()).getStringList('draft') ??
      ['', '', '', '0'];
  Future<void> saveDraft(List<String> fields, bool consent) async {
    final ok = await (await SharedPreferences.getInstance()).setStringList(
      'draft',
      [...fields, consent ? '1' : '0'],
    );
    if (!ok) throw StateError('draft');
  }

  Future<void> add(List<String> fields, double d, List<double> roots) =>
      database.add(fields, d, roots);

  Future<List<Map<String, Object?>>> history() => database.history();
}

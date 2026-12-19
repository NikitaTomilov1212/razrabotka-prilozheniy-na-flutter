import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DBProvider {
  final DatabaseFactory factory;
  final String? path;
  DBProvider(this.factory, {this.path});
  Future<Database>? _opening;
  Future<Database> get db async {
    try {
      return await (_opening ??= _open());
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async => factory.openDatabase(
    path ?? p.join(await factory.getDatabasesPath(), 'history.db'),
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE history(id INTEGER PRIMARY KEY, a TEXT NOT NULL,b TEXT NOT NULL,c TEXT NOT NULL,d REAL NOT NULL,x1 REAL,x2 REAL)',
      ),
    ),
  );
  Future<void> add(List<String> fields, double d, List<double> roots) async {
    await (await db).insert('history', {
      'a': fields[0],
      'b': fields[1],
      'c': fields[2],
      'd': d,
      'x1': roots.firstOrNull,
      'x2': roots.length == 2 ? roots.last : null,
    });
  }

  Future<List<Map<String, Object?>>> history() async =>
      (await db).query('history', orderBy: 'id DESC');
}

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:my_app/data/lab_storage.dart';

LabStorage testStore() {
  SharedPreferences.setMockInitialValues({});
  sqfliteFfiInit();
  return LabStorage(databaseFactoryFfi, path: inMemoryDatabasePath);
}

class WidgetStore extends LabStorage {
  WidgetStore() : super(databaseFactoryFfi);
  final rows = <Map<String, Object?>>[];
  @override
  Future<void> add(List<String> fields, double d, List<double> roots) async {
    rows.insert(0, {
      'a': fields[0],
      'b': fields[1],
      'c': fields[2],
      'd': d,
      'x1': roots.firstOrNull,
      'x2': roots.length == 2 ? roots.last : null,
    });
  }

  @override
  Future<List<Map<String, Object?>>> history() async => rows;
}

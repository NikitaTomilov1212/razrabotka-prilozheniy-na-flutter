import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/data/lab_storage.dart';
import 'package:my_app/screens/cubit/main_screen_cubit.dart';
import 'package:my_app/screens/cubit/history_screen_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test(
    'Reopening the database restores all valid results newest first',
    () async {
      SharedPreferences.setMockInitialValues({});
      sqfliteFfiInit();
      final dir = await Directory.systemTemp.createTemp('roots-test');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/history.db';
      final first = LabStorage(databaseFactoryFfi, path: path);
      final c = CalculatorCubit(first);
      await c.restore();
      await c.calculate();
      c.change(0, '1');
      c.change(1, '-5');
      c.change(2, '6');
      c.agree(true);
      await c.calculate();
      c.edit();
      c.change(1, '0');
      c.change(2, '1');
      await c.calculate();
      await c.close();
      await (await first.database.db).close();
      final next = LabStorage(databaseFactoryFfi, path: path);
      final second = CalculatorCubit(next);
      await second.restore();
      expect(second.state.fields, ['1', '0', '1']);
      expect(second.state.consent, true);
      final h = HistoryCubit(next);
      await h.load();
      final rows = h.state.requireData;
      expect(rows.length, 2);
      expect(rows.first['d'], -4);
      expect(rows.first['x1'], null);
      expect(rows.last['b'], '-5');
      expect(rows.last['x1'], 2);
      expect(rows.last['x2'], 3);
      await h.close();
      await second.close();
      await (await next.database.db).close();
    },
  );
}

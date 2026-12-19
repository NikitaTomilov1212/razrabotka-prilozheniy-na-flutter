import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/lab_storage.dart';

class HistoryCubit extends Cubit<AsyncSnapshot<List<Map<String, Object?>>>> {
  final LabStorage store;
  HistoryCubit(this.store) : super(const AsyncSnapshot.waiting());
  Future<void> load() async {
    emit(const AsyncSnapshot.waiting());
    try {
      final rows = await store.history();
      if (!isClosed) emit(AsyncSnapshot.withData(ConnectionState.done, rows));
    } catch (e) {
      if (!isClosed) emit(AsyncSnapshot.withError(ConnectionState.done, e));
    }
  }
}

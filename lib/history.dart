import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'storage.dart';
import 'main.dart' show fmt;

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

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('История расчётов')),
    body: BlocBuilder<HistoryCubit, AsyncSnapshot<List<Map<String, Object?>>>>(
      builder: (context, s) {
        if (s.hasError) {
          return Center(
            child: TextButton(
              onPressed: context.read<HistoryCubit>().load,
              child: const Text('Ошибка загрузки. Повторить'),
            ),
          );
        }
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final rows = s.requireData;
        if (rows.isEmpty) {
          return const Center(
            child: Text('Здесь появятся выполненные расчёты'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final r = rows[i];
            final roots = [
              r['x1'],
              r['x2'],
            ].whereType<num>().map((v) => fmt(v.toDouble())).join(', ');
            return Card(
              child: ListTile(
                title: Text('a = ${r["a"]}    b = ${r["b"]}    c = ${r["c"]}'),
                subtitle: Text(
                  'D = ${fmt((r["d"] as num).toDouble())}\n${roots.isEmpty ? "Действительных корней нет" : "Корни: $roots"}',
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

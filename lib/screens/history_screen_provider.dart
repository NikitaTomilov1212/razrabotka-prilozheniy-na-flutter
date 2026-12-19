import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/lab_storage.dart';
import 'cubit/history_screen_cubit.dart';
import 'history_screen.dart';

class HistoryScreenProvider extends StatelessWidget {
  final LabStorage store;
  const HistoryScreenProvider({super.key, required this.store});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HistoryCubit(store)..load(),
    child: const HistoryScreen(),
  );
}

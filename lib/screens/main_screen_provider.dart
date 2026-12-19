import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/lab_storage.dart';
import 'cubit/main_screen_cubit.dart';
import 'main_screen.dart';

class MainScreenProvider extends StatelessWidget {
  final LabStorage store;
  const MainScreenProvider({super.key, required this.store});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CalculatorCubit(store)..restore(),
    child: const MainScreen(),
  );
}

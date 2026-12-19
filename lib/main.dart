import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'data/lab_storage.dart';
import 'screens/main_screen.dart' show teal;
import 'screens/main_screen_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(Lab(store: LabStorage(databaseFactory)));
}

class Lab extends StatelessWidget {
  final LabStorage store;
  const Lab({super.key, required this.store});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Корни уравнения • ЛР 5',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
      scaffoldBackgroundColor: const Color(0xfff1f5f7),
    ),
    home: MainScreenProvider(store: store),
  );
}

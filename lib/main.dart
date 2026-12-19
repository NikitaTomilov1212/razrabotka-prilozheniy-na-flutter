import 'package:material_ui/material_ui.dart';

import 'screens/main_screen.dart' show teal;
import 'screens/main_screen_provider.dart';

void main() => runApp(const Lab());

class Lab extends StatelessWidget {
  const Lab({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Корни уравнения • ЛР 4',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
      scaffoldBackgroundColor: const Color(0xfff1f5f7),
    ),
    home: const MainScreenProvider(),
  );
}

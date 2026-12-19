import 'package:material_ui/material_ui.dart';

import 'screens/gallery_screen_provider.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Фотогалерея • ЛР 6',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff28564c),
        surface: const Color(0xfff8f6f0),
      ),
    ),
    home: const GalleryScreenProvider(),
  );
}

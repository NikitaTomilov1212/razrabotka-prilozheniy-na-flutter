import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import '../requests/api.dart';
import 'cubit/gallery_cubit.dart';
import 'gallery_screen.dart';

class GalleryScreenProvider extends StatelessWidget {
  const GalleryScreenProvider({super.key});

  @override
  Widget build(BuildContext context) => RepositoryProvider<http.Client>(
    create: (_) => http.Client(),
    dispose: (client) => client.close(),
    child: BlocProvider(
      create: (context) =>
          GalleryCubit(PhotoApi(context.read<http.Client>()))..load(),
      child: const GalleryScreen(),
    ),
  );
}

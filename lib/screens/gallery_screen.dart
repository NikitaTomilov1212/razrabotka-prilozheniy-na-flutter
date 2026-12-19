import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/photo.dart';
import 'cubit/gallery_cubit.dart';
import 'photo_screen.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reload = context.read<GalleryCubit>().load;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Фотогалерея'),
            Text('Томилов Никита Павлович', style: TextStyle(fontSize: 13)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Обновить галерею',
            onPressed: reload,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<GalleryCubit, GalleryState>(
          builder: (context, state) => switch (state) {
            GalleryLoading() => const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Загрузка фотографий',
              ),
            ),
            GalleryError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 40),
                    const SizedBox(height: 12),
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: reload,
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            ),
            GalleryLoaded(:final photos) => _PhotoList(
              photos: photos,
              reload: reload,
            ),
          },
        ),
      ),
    );
  }
}

class _PhotoList extends StatelessWidget {
  const _PhotoList({required this.photos, required this.reload});

  final List<Photo> photos;
  final Future<void> Function() reload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: RefreshIndicator(
          onRefresh: reload,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            itemCount: photos.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              if (index == 0) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xff1d4037),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ЛР № 6 · Взаимодействие с сетью',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: const Color(0xffc7e1d4),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${photos.length} фотографий',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Источник — Lorem Picsum',
                          style: TextStyle(color: Color(0xffe6f0ea)),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final photo = photos[index - 1];
              return Card(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.zero,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PhotoScreen(photo: photo),
                    ),
                  ),
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: NetworkPhoto(photo: photo, fit: BoxFit.cover),
                      ),
                      ListTile(
                        title: Text(photo.author),
                        subtitle: Text(
                          '${photo.width} × ${photo.height} · № ${photo.id}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

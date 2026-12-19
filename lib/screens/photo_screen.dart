import 'package:material_ui/material_ui.dart';

import '../models/photo.dart';

class PhotoScreen extends StatelessWidget {
  const PhotoScreen({super.key, required this.photo});

  final Photo photo;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Фотография № ${photo.id}')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: (photo.width / photo.height).clamp(0.7, 2.2),
                  child: NetworkPhoto(photo: photo, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                photo.author,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 5),
              Text(
                'Размер оригинала · ${photo.width} × ${photo.height} пикселей',
              ),
              const SizedBox(height: 16),
              const Text('Страница фотографии'),
              SelectableText(photo.source.toString()),
              const SizedBox(height: 12),
              const Text('Ссылка на оригинал'),
              SelectableText(photo.original.toString()),
            ],
          ),
        ),
      ),
    ),
  );
}

class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({super.key, required this.photo, required this.fit});

  final Photo photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.network(
    photo.preview(900).toString(),
    fit: fit,
    semanticLabel: 'Фотография, автор ${photo.author}',
    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
      if (wasSynchronouslyLoaded || frame != null) return child;
      return const Center(child: CircularProgressIndicator());
    },
    errorBuilder: (context, error, stackTrace) => const Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Не удалось загрузить изображение',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

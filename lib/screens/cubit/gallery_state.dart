part of 'gallery_cubit.dart';

sealed class GalleryState {
  const GalleryState();
}

final class GalleryLoading extends GalleryState {
  const GalleryLoading();
}

final class GalleryLoaded extends GalleryState {
  const GalleryLoaded(this.photos);
  final List<Photo> photos;
}

final class GalleryError extends GalleryState {
  const GalleryError(this.message);
  final String message;
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/photo.dart';
import '../../requests/api.dart';

part 'gallery_state.dart';

class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit(this.api) : super(const GalleryLoading());

  final PhotoApi api;
  bool _isLoading = false;

  Future<void> load() async {
    if (_isLoading || isClosed) return;
    _isLoading = true;
    emit(const GalleryLoading());
    try {
      final photos = await api.fetchPhotos();
      if (!isClosed) emit(GalleryLoaded(photos));
    } on TimeoutException {
      _error('Сервис не ответил вовремя. Попробуйте ещё раз.');
    } on PhotoApiException catch (error) {
      _error('Сервис вернул ошибку HTTP ${error.statusCode}.');
    } on FormatException {
      _error('Сервис вернул данные в неожиданном формате.');
    } catch (_) {
      _error(
        'Не удалось получить фотографии. Проверьте подключение к интернету.',
      );
    } finally {
      _isLoading = false;
    }
  }

  void _error(String message) {
    if (!isClosed) emit(GalleryError(message));
  }
}

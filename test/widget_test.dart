import 'dart:convert';

import 'package:flutter_lab6/requests/api.dart';
import 'package:flutter_lab6/screens/cubit/gallery_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final data = List.generate(
  10,
  (id) => {
    'id': '$id',
    'author': 'Автор $id',
    'width': 3000,
    'height': 2000,
    'url': 'https://unsplash.com/photos/$id',
    'download_url': 'https://picsum.photos/id/$id/3000/2000',
  },
);

void main() {
  test('HTTP GET requests and parses exactly ten distinct photos', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.host, 'picsum.photos');
      expect(request.url.path, '/v2/list');
      expect(request.url.queryParameters['limit'], '10');
      return http.Response(
        jsonEncode(data),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final photos = await PhotoApi(client).fetchPhotos();
    expect(photos.map((photo) => photo.id).toSet(), hasLength(10));
    expect(photos.first.author, 'Автор 0');
    expect(photos.first.preview(900).path, '/id/0/900/600');
    expect(photos.first.toJson(), data.first);
  });

  test('Cubit exposes an HTTP error and loads again after retry', () async {
    var calls = 0;
    final client = MockClient(
      (_) async => ++calls == 1
          ? http.Response('Unavailable', 503)
          : http.Response.bytes(utf8.encode(jsonEncode(data)), 200),
    );
    final cubit = GalleryCubit(PhotoApi(client));
    addTearDown(cubit.close);
    expect(cubit.state, isA<GalleryLoading>());
    await cubit.load();
    expect((cubit.state as GalleryError).message, contains('503'));
    await cubit.load();
    expect((cubit.state as GalleryLoaded).photos, hasLength(10));
  });

  test('Rejects an invalid JSON payload', () async {
    final client = MockClient((_) async => http.Response('[]', 200));
    await expectLater(PhotoApi(client).fetchPhotos(), throwsFormatException);
  });
}

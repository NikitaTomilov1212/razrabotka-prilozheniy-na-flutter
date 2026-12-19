import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/photo.dart';

class PhotoApi {
  PhotoApi(this.client);

  static const photoLimit = 10;
  final http.Client client;

  Future<List<Photo>> fetchPhotos() async {
    final uri = Uri.https('picsum.photos', '/v2/list', {
      'page': '16',
      'limit': '$photoLimit',
    });
    final response = await client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw PhotoApiException(response.statusCode);
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! List || json.length != photoLimit) {
      throw const FormatException(
        'Сервис вернул неверное количество фотографий',
      );
    }
    final photos = json
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Ожидался объект фотографии');
          }
          return Photo.fromJson(item);
        })
        .toList(growable: false);
    return List.unmodifiable(photos);
  }
}

class PhotoApiException implements Exception {
  const PhotoApiException(this.statusCode);
  final int statusCode;
}

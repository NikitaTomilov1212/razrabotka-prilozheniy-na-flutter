class Photo {
  const Photo({
    required this.id,
    required this.author,
    required this.width,
    required this.height,
    required this.source,
    required this.original,
  });

  final String id;
  final String author;
  final int width;
  final int height;
  final Uri source;
  final Uri original;

  factory Photo.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final author = json['author'];
    final width = json['width'];
    final height = json['height'];
    if (id is! String ||
        !RegExp(r'^\d+$').hasMatch(id) ||
        author is! String ||
        author.trim().isEmpty ||
        width is! int ||
        width <= 0 ||
        height is! int ||
        height <= 0) {
      throw const FormatException('Некорректное описание фотографии');
    }
    return Photo(
      id: id,
      author: author,
      width: width,
      height: height,
      source: _readUri(json['url']),
      original: _readUri(json['download_url']),
    );
  }

  static Uri _readUri(Object? value) {
    final uri = value is String ? Uri.tryParse(value) : null;
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('Некорректная ссылка на фотографию');
    }
    return uri;
  }

  Uri preview(int pixels) => Uri.https(
    'picsum.photos',
    '/id/$id/$pixels/${(pixels * height / width).round()}',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'author': author,
    'width': width,
    'height': height,
    'url': source.toString(),
    'download_url': original.toString(),
  };
}

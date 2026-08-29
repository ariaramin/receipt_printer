/// A displayable platform failure without browser internals or stack traces.
final class GalleryPlatformException implements Exception {
  const GalleryPlatformException(this.message);

  final String message;

  @override
  String toString() => message;
}

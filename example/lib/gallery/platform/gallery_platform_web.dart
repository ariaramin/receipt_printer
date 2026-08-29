import 'package:web/web.dart' as web;

import 'gallery_platform_exception.dart';

class GalleryPlatform {
  /// Opens only absolute HTTP(S) URLs without credentials, with opener detached.
  /// Validation checks URL structure, not the destination's trustworthiness.
  Future<void> openExternal(String url) async {
    final destination = _externalUrl(url);
    web.Window? opened;
    try {
      // Open a blank page first so popup blocking is distinguishable from the
      // null return value produced by the noopener window feature.
      opened = web.window.open('about:blank', '_blank');
      if (opened == null) {
        throw const GalleryPlatformException(
          'The browser blocked this link. Allow popups and try again.',
        );
      }
      opened.opener = null;
      opened.location.replace(destination);
    } on GalleryPlatformException {
      rethrow;
    } catch (_) {
      opened?.close();
      throw const GalleryPlatformException(
        'Cannot open this link in your browser.',
      );
    }
  }

  String _externalUrl(String value) {
    const invalid = GalleryPlatformException(
      'Use a complete http:// or https:// link without credentials or whitespace.',
    );
    if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(value) ||
        RegExp(r'[\x00-\x20\x7f\\]').hasMatch(value)) {
      throw invalid;
    }
    try {
      final url = web.URL(value);
      if ((url.protocol != 'https:' && url.protocol != 'http:') ||
          url.hostname.isEmpty ||
          url.username.isNotEmpty ||
          url.password.isNotEmpty) {
        throw invalid;
      }
      return url.href;
    } catch (_) {
      throw invalid;
    }
  }
}

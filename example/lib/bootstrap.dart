import 'dart:async';

import 'package:flutter/material.dart';

import 'gallery_strings.dart';
import 'gallery/gallery_app.dart';

abstract final class Bootstrap {
  static void run() => runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      ErrorWidget.builder = (_) => const ColoredBox(
        color: Colors.white,
        child: Center(
          child: Text(
            GalleryStrings.renderError,
            textDirection: TextDirection.ltr,
            style: TextStyle(color: Colors.black),
          ),
        ),
      );
      runApp(const GalleryApp());
    },
    (error, stack) => FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    ),
  );
}

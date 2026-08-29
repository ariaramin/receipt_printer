import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'gallery_controller.dart';
import 'gallery_page.dart';
import 'gallery_theme.dart';

class GalleryApp extends StatefulWidget {
  const GalleryApp({this.initialLocation, super.key});
  final String? initialLocation;
  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late final controller = GalleryController();
  late final router = GoRouter(
    initialLocation: widget.initialLocation,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => GalleryPage(controller: controller),
      ),
      GoRoute(path: '/gallery', redirect: (_, _) => '/'),
    ],
    errorBuilder: (context, _) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => context.go('/'),
          child: const Text('Page not found. Return to Gallery.'),
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Receipt Printer · Gallery',
    debugShowCheckedModeBanner: false,
    theme: GalleryTheme.light,
    routerConfig: router,
  );
  @override
  void dispose() {
    router.dispose();
    controller.dispose();
    super.dispose();
  }
}

import 'dart:io';
import 'dart:ui' show FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:receipt_printer/receipt_printer.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  testWidgets('profile lazy scrolling and repeated receipt rebuilds', (
    tester,
  ) async {
    expect(kProfileMode, isTrue, reason: 'Run with flutter drive --profile');
    final results = <String, Object?>{};
    for (final count in [10, 100, 500, 1000]) {
      final scroll = ScrollController();
      final receipt = Receipt(
        items: List.generate(
          count,
          (i) => ReceiptItem(
            title:
                'Product $i / \u06a9\u0627\u0644\u0627\u06cc \u0646\u0645\u0648\u0646\u0647',
            unitPrice: 1250,
          ),
        ),
      );
      Widget surface() => MaterialApp(
        home: Center(
          child: ReceiptPrinter(
            outputHeight: 500,
            style: const ReceiptPrinterStyle.terminal(),
            child: ReceiptView.scrollable(
              receipt: receipt,
              controller: scroll,
              theme: const ReceiptThemeData(
                bodyStyle: TextStyle(fontFamily: 'Vazirmatn', fontSize: 12),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(surface());
      await tester.pumpAndSettle();
      final timings = <FrameTiming>[];
      void collect(List<FrameTiming> values) => timings.addAll(values);
      WidgetsBinding.instance.addTimingsCallback(collect);
      final rssBefore = ProcessInfo.currentRss;
      await binding.traceAction(() async {
        for (var repeat = 0; repeat < 3; repeat++) {
          await scroll.animateTo(
            scroll.position.maxScrollExtent,
            duration: const Duration(seconds: 2),
            curve: Curves.linear,
          );
          await scroll.animateTo(
            0,
            duration: const Duration(seconds: 1),
            curve: Curves.linear,
          );
          await tester.pumpWidget(surface());
        }
      }, reportKey: 'timeline_$count');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      WidgetsBinding.instance.removeTimingsCallback(collect);
      final builds = timings.map((f) => f.buildDuration.inMicroseconds).toList()
        ..sort();
      final rasters =
          timings.map((f) => f.rasterDuration.inMicroseconds).toList()..sort();
      expect(builds, isNotEmpty);
      results['$count'] = {
        'frames': builds.length,
        'build_p95_us': builds[((builds.length - 1) * .95).ceil()],
        'raster_p95_us': rasters[((rasters.length - 1) * .95).ceil()],
        'build_max_us': builds.last,
        'raster_max_us': rasters.last,
        'over_60hz_budget': timings
            .where(
              (f) =>
                  f.buildDuration.inMicroseconds > 16667 ||
                  f.rasterDuration.inMicroseconds > 16667,
            )
            .length,
        'rss_before_bytes': rssBefore,
        'rss_after_bytes': ProcessInfo.currentRss,
      };
      await tester.pumpWidget(const SizedBox());
      scroll.dispose();
    }
    binding.reportData!['summary'] = results;
  });
}

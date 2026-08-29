import 'package:flutter/material.dart';
import 'package:receipt_printer/receipt_printer.dart';

/// Run with flutter run -t lib/capture_example.dart.
void main() => runApp(const MaterialApp(home: CaptureExample()));

/// Minimal package-only example with owned capture-controller lifecycle.
class CaptureExample extends StatefulWidget {
  const CaptureExample({super.key});
  @override
  State<CaptureExample> createState() => _CaptureExampleState();
}

class _CaptureExampleState extends State<CaptureExample> {
  final _printer = ReceiptPrinterController();
  final _busy = ValueNotifier(false);
  @override
  void dispose() {
    _printer.dispose();
    _busy.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    if (_busy.value) return;
    _busy.value = true;
    try {
      final bytes = await _printer.captureReceipt(
        options: const ReceiptCaptureOptions(pixelRatio: 2, padding: 24),
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Full receipt PNG'),
          content: SingleChildScrollView(
            child: Image.memory(bytes, semanticLabel: 'Captured receipt'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } on ArgumentError catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reduce capture resolution for this document.'),
          ),
        );
      }
    } on StateError catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wait for the receipt to paint, then retry.'),
          ),
        );
      }
    } finally {
      if (mounted) _busy.value = false;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Receipt capture')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: ReceiptPrinter(
          controller: _printer,
          labels: const ReceiptPrinterLabels(complete: 'Preview ready'),
          child: ReceiptView(
            receipt: Receipt(
              title: 'NORTH / COFFEE',
              items: [ReceiptItem(title: 'Flat white', unitPrice: 450)],
              totals: [
                ReceiptTotal(label: 'Total', amount: 450, emphasized: true),
              ],
              footer: 'Thank you.',
            ),
            formatter: ReceiptFormatter(currency: 'USD'),
            paperStyle: const ReceiptPaperStyle(
              bottomEdge: ReceiptPaperEdge(
                shape: ReceiptPaperEdgeShape.softTorn,
              ),
            ),
          ),
        ),
      ),
    ),
    floatingActionButton: ValueListenableBuilder(
      valueListenable: _busy,
      builder: (_, busy, _) => FloatingActionButton.extended(
        onPressed: busy ? null : _capture,
        icon: const Icon(Icons.photo_camera_outlined),
        label: Text(busy ? 'Capturing…' : 'Capture Receipt'),
      ),
    ),
  );
}

/// Externally controlled visualization stages; these do not initiate payment.
enum ReceiptPrinterStage { processing, printing, complete }

/// Localized machine announcements, independent of receipt money labels.
class ReceiptPrinterLabels {
  /// English defaults; override every string for application terminology.
  const ReceiptPrinterLabels({
    this.processing = 'Processing payment',
    this.printing = 'Printing receipt',
    this.complete = 'Payment approved',
  });

  /// Opt-in Persian translations; text direction alone never selects these.
  const ReceiptPrinterLabels.persian()
    : processing =
          '\u062f\u0631 \u062d\u0627\u0644 \u062a\u0623\u06cc\u06cc\u062f \u067e\u0631\u062f\u0627\u062e\u062a',
      printing = '\u062f\u0631 \u062d\u0627\u0644 \u0686\u0627\u067e \u0631\u0633\u06cc\u062f',
      complete =
          '\u067e\u0631\u062f\u0627\u062e\u062a \u0628\u0627 \u0645\u0648\u0641\u0642\u06cc\u062a \u0627\u0646\u062c\u0627\u0645 \u0634\u062f';

  /// Processing announcement.
  final String processing;

  /// Printing announcement.
  final String printing;

  /// Completed announcement.
  final String complete;

  /// Resolves the status message without changing the stage.
  String forStage(ReceiptPrinterStage stage) => switch (stage) {
    ReceiptPrinterStage.processing => processing,
    ReceiptPrinterStage.printing => printing,
    ReceiptPrinterStage.complete => complete,
  };
}

import 'package:flutter/material.dart';
import 'package:receipt_printer/receipt_printer.dart';

class GalleryPresetCard extends StatelessWidget {
  const GalleryPresetCard({
    required this.preset,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final ReceiptPrinterPreset preset;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final categoryLabel = switch (preset.id) {
      'kitchenOrder' => 'Kitchen',
      'mobileTerminal' => 'Mobile POS',
      'parkingPass' => 'Kiosk',
      'artisanBakery' => 'Bakery & Deli',
      'cinemaTicket' => 'Admission',
      'discountToken' => 'Coupon',
      'modern' => 'Specialty',
      'posCounter' => 'Supermarket',
      _ => 'POS',
    };

    return Semantics(
      selected: selected,
      button: true,
      label: preset.name,
      child: Material(
        color: selected
            ? colors.primary.withValues(alpha: 0.06)
            : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          hoverColor: colors.primary.withValues(alpha: 0.04),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: Container(
                      width: 60,
                      height: 108,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: RepaintBoundary(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: SizedBox(
                            width: preset.shell.width,
                            child: ReceiptPrinter(
                              preset: preset,
                              interaction: const ReceiptRipConfig(),
                              confetti: const ReceiptConfettiConfig(),
                              child: ReceiptView(
                                receipt: preset.receipt,
                                formatter: ReceiptFormatter(currency: 'USD'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? colors.primary.withValues(alpha: 0.15)
                                  : colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              categoryLabel,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            '${preset.paperWidthMm}mm',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        preset.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              fontSize: 13,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        preset.personality,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(fontSize: 10.5),
                      ),
                      if (selected) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Active',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receipt_printer/receipt_printer.dart';

import '../gallery_controller.dart';
import 'gallery_preset_card.dart';

class GalleryPresets extends StatefulWidget {
  const GalleryPresets({required this.controller, super.key});
  final GalleryController controller;

  @override
  State<GalleryPresets> createState() => _GalleryPresetsState();
}

class _GalleryPresetsState extends State<GalleryPresets> {
  String _selectedCategory = 'All';

  static const _categories = [
    'All',
    'Retail & POS',
    'Kitchen & Dining',
    'Mobile & Kiosk',
    'Tickets & Passes',
  ];

  List<ReceiptPrinterPreset> _filterPresets(String category) =>
      switch (category) {
        'Retail & POS' => [
          ReceiptPrinterPreset.classicThermal,
          ReceiptPrinterPreset.modern,
          ReceiptPrinterPreset.posCounter,
        ],
        'Kitchen & Dining' => [
          ReceiptPrinterPreset.kitchenOrder,
          ReceiptPrinterPreset.artisanBakery,
        ],
        'Mobile & Kiosk' => [
          ReceiptPrinterPreset.mobileTerminal,
          ReceiptPrinterPreset.parkingPass,
        ],
        'Tickets & Passes' => [
          ReceiptPrinterPreset.cinemaTicket,
          ReceiptPrinterPreset.discountToken,
        ],
        _ => ReceiptPrinterPreset.all,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filtered = _filterPresets(_selectedCategory);

    return Focus(
      focusNode: widget.controller.presetsFocus,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        final delta = event.logicalKey == LogicalKeyboardKey.arrowRight
            ? 1
            : event.logicalKey == LogicalKeyboardKey.arrowLeft
            ? -1
            : 0;
        if (delta == 0) return KeyEventResult.ignored;
        final index = ReceiptPrinterPreset.all.indexOf(
          widget.controller.config.preset,
        );
        widget.controller.select(
          ReceiptPrinterPreset.all[(index + delta) %
              ReceiptPrinterPreset.all.length],
        );
        return KeyEventResult.handled;
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  final count = _filterPresets(category).length;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 10),
                    child: FilterChip(
                      selected: isSelected,
                      showCheckmark: false,
                      label: Text('$category ($count)'),
                      labelStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      backgroundColor: colors.surfaceContainerLow,
                      selectedColor: colors.primary.withValues(alpha: 0.12),
                      side: BorderSide(
                        color: isSelected
                            ? colors.primary
                            : colors.outlineVariant,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          SizedBox(
            height: 148 + (MediaQuery.textScalerOf(context).scale(14) - 14) * 6,
            child: LayoutBuilder(
              builder: (context, box) => ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                scrollDirection: Axis.horizontal,
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, index) => SizedBox(
                  width: box.maxWidth >= 1350
                      ? (box.maxWidth - 120) / filtered.length.clamp(1, 5)
                      : 230,
                  child: GalleryPresetCard(
                    preset: filtered[index],
                    selected:
                        widget.controller.config.preset == filtered[index],
                    onPressed: () =>
                        widget.controller.focusPreset(filtered[index]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

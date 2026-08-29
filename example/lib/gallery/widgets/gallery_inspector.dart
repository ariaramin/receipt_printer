import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import '../gallery_fields.dart';
import 'gallery_settings.dart';

class GalleryInspector extends StatelessWidget {
  const GalleryInspector({required this.controller, super.key});
  final GalleryController controller;

  IconData _iconForGroup(String group) => switch (group) {
    'Printer' => Icons.print_outlined,
    'Paper' => Icons.receipt_outlined,
    'Receipt' => Icons.edit_note_outlined,
    'Interaction' => Icons.touch_app_outlined,
    _ => Icons.tune_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: colors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: galleryFields.keys.map((group) {
                      final isSelected = controller.group == group;

                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Material(
                          color: isSelected
                              ? colors.primary.withValues(alpha: 0.12)
                              : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: isSelected
                                  ? colors.primary.withValues(alpha: 0.3)
                                  : Colors.transparent,
                            ),
                          ),
                          child: InkWell(
                            onTap: () => controller.setGroup(group),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _iconForGroup(group),
                                    size: 15,
                                    color: isSelected
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    group,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Tooltip(
                message: 'Reset customizations to preset defaults',
                child: IconButton(
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(32, 32),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: controller.reset,
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(child: GallerySettings(controller: controller)),
      ],
    );
  }
}

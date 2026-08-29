import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import 'github_star_button.dart';
import 'pub_dev_button.dart';

class GalleryHeader extends StatelessWidget {
  const GalleryHeader({required this.controller, super.key});
  final GalleryController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: LayoutBuilder(
        builder: (context, box) {
          final isNarrow = box.maxWidth < 680;

          return Row(
            children: [
              Icon(Icons.receipt_long_rounded, color: colors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'receipt_printer',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isNarrow) ...[
                          GitHubStarButton(
                            onTap: () => controller.open(
                              'https://github.com/ariaramin/receipt_printer',
                            ),
                          ),
                          const SizedBox(width: 8),
                          PubDevButton(
                            onTap: () => controller.open(
                              'https://pub.dev/packages/receipt_printer',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 1,
                            height: 22,
                            color: Theme.of(context).dividerColor,
                          ),
                          const SizedBox(width: 10),
                        ] else ...[
                          GitHubStarButton(
                            compact: true,
                            onTap: () => controller.open(
                              'https://github.com/ariaramin/receipt_printer',
                            ),
                          ),
                          const SizedBox(width: 6),
                          PubDevButton(
                            compact: true,
                            onTap: () => controller.open(
                              'https://pub.dev/packages/receipt_printer',
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        FilledButton.icon(
                          onPressed: controller.copy,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            minimumSize: const Size(0, 36),
                          ),
                          icon: Icon(
                            controller.copied
                                ? Icons.check_rounded
                                : Icons.copy_rounded,
                            size: 14,
                          ),
                          label: Text(
                            controller.copied ? 'Copied' : 'Copy API',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

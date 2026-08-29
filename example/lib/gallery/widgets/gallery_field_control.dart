import 'package:flutter/material.dart';

import '../gallery_controller.dart';
import '../gallery_field.dart';
import 'gallery_input.dart';

class GalleryFieldControl extends StatelessWidget {
  const GalleryFieldControl({
    required this.field,
    required this.controller,
    super.key,
  });
  final GalleryField field;
  final GalleryController controller;
  @override
  Widget build(BuildContext context) {
    final value = controller.config.value(field.key);
    void change(Object v) => controller.edit(field.key, v);
    final reset = IconButton(
      tooltip: 'Reset ${field.label.toLowerCase()}',
      onPressed: controller.config.overrides.containsKey(field.key)
          ? () => change(controller.config.defaultValue(field.key))
          : null,
      icon: const Icon(Icons.restart_alt, size: 16),
    );
    return switch (field.kind) {
      GalleryFieldKind.toggle => SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(field.label, style: Theme.of(context).textTheme.bodyMedium),
        value: value as bool,
        onChanged: change,
      ),
      GalleryFieldKind.choice => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: DropdownButtonFormField<String>(
          key: ValueKey('${field.key}:$value'),
          initialValue: value as String,
          isExpanded: true,
          decoration: InputDecoration(labelText: field.label),
          items: field.options.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (v) {
            if (v != null) change(v);
          },
        ),
      ),
      GalleryFieldKind.color => GalleryInput(
        label: field.label,
        value: value,
        validate: field.validate,
        onChanged: change,
        suffix: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.circle,
              color: controller.config.color(field.key),
              size: 22,
            ),
            reset,
          ],
        ),
      ),
      GalleryFieldKind.number => Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  field.label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text((value as num).toStringAsFixed(field.max <= 1 ? 2 : 0)),
              reset,
            ],
          ),
          Semantics(
            label: field.label,
            child: Slider(
              value: value.toDouble(),
              min: field.min,
              max: field.max,
              divisions: field.max <= 1 ? 30 : (field.max - field.min).round(),
              onChanged: (v) => change(
                field.max <= 1
                    ? double.parse(v.toStringAsFixed(2))
                    : v.roundToDouble(),
              ),
            ),
          ),
        ],
      ),
    };
  }
}

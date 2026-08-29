import 'package:flutter/material.dart';

class GalleryInput extends StatefulWidget {
  const GalleryInput({
    required this.label,
    required this.value,
    required this.onChanged,
    this.validate,
    this.help,
    this.suffix,
    super.key,
  });
  final String label;
  final Object value;
  final ValueChanged<Object> onChanged;
  final String? Function(String)? validate;
  final String? help;
  final Widget? suffix;
  @override
  State<GalleryInput> createState() => _GalleryInputState();
}

class _GalleryInputState extends State<GalleryInput> {
  late final _text = TextEditingController(text: widget.value.toString());
  @override
  void didUpdateWidget(GalleryInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        _text.text != widget.value.toString()) {
      _text.value = TextEditingValue(
        text: widget.value.toString(),
        selection: TextSelection.collapsed(
          offset: widget.value.toString().length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: _text,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: widget.suffix,
        helperText: widget.help,
        helperMaxLines: 3,
        errorMaxLines: 3,
      ),
      keyboardType: widget.value is int
          ? const TextInputType.numberWithOptions(signed: true)
          : TextInputType.text,
      minLines: 1,
      maxLines: widget.value is int ? 1 : 3,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => widget.validate?.call(value ?? ''),
      onChanged: (value) {
        final parsed = widget.value is int ? int.tryParse(value) : value;
        if (parsed != null && widget.validate?.call(value) == null) {
          widget.onChanged(parsed);
        }
      },
    ),
  );
}

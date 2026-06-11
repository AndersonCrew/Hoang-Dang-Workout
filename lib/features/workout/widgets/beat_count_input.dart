import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BeatCountInput extends StatefulWidget {
  const BeatCountInput({
    required this.title,
    required this.value,
    required this.enabled,
    required this.suffix,
    required this.helperText,
    required this.icon,
    required this.min,
    required this.max,
    required this.onChanged,
    super.key,
  });

  final String title;
  final int value;
  final bool enabled;
  final String suffix;
  final String helperText;
  final IconData icon;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  State<BeatCountInput> createState() => _BeatCountInputState();
}

class _BeatCountInputState extends State<BeatCountInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant BeatCountInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focusNode.hasFocus) {
      _controller.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(widget.icon, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
                decoration: InputDecoration(
                  labelText: widget.title,
                  helperText: _errorText == null ? widget.helperText : null,
                  errorText: _errorText,
                  suffixText: widget.suffix,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  isDense: true,
                ),
                onSubmitted: _submit,
                onTapOutside: (_) {
                  _focusNode.unfocus();
                  _submit(_controller.text);
                },
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              onPressed: widget.enabled && widget.value > widget.min
                  ? () => _setValue(widget.value - 1)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              onPressed: widget.enabled && widget.value < widget.max
                  ? () => _setValue(widget.value + 1)
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }

  void _setValue(int value) {
    if (_errorText != null) {
      setState(() => _errorText = null);
    }
    _controller.text = value.toString();
    widget.onChanged(value);
  }

  void _submit(String value) {
    final parsed = int.tryParse(value);
    if (parsed == null) {
      setState(() => _errorText = 'Vui lòng nhập số');
      _controller.text = widget.value.toString();
      return;
    }

    if (parsed < widget.min) {
      setState(() => _errorText = 'Tối thiểu ${widget.min} ${widget.suffix}');
      _controller.text = widget.value.toString();
      return;
    }

    setState(() => _errorText = null);
    final nextValue = parsed.clamp(widget.min, widget.max);
    _controller.text = nextValue.toString();
    widget.onChanged(nextValue);
  }
}

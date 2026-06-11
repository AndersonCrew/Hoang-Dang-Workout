import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SettingsNumberSliderTile extends StatefulWidget {
  const SettingsNumberSliderTile({
    required this.title,
    required this.value,
    required this.suffix,
    required this.min,
    required this.max,
    required this.onChanged,
    super.key,
  });

  final String title;
  final int value;
  final String suffix;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  State<SettingsNumberSliderTile> createState() =>
      _SettingsNumberSliderTileState();
}

class _SettingsNumberSliderTileState extends State<SettingsNumberSliderTile> {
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
  void didUpdateWidget(covariant SettingsNumberSliderTile oldWidget) {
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                SizedBox(
                  width: 104,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      suffixText: widget.suffix,
                      errorText: _errorText,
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
              ],
            ),
            Slider(
              value: widget.value.toDouble(),
              min: widget.min.toDouble(),
              max: widget.max.toDouble(),
              divisions: widget.max - widget.min,
              label: '${widget.value} ${widget.suffix}',
              onChanged: (value) {
                final next = value.round();
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
                _controller.text = next.toString();
                widget.onChanged(next);
              },
            ),
          ],
        ),
      ),
    );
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

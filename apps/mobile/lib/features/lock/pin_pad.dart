import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/spacing.dart';

/// PIN dots and a numeric keypad. Digits are always Western and the keypad
/// keeps the phone layout in both RTL and LTR.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.length,
    required this.onCompleted,
    this.title,
    this.errorText,
    this.enabled = true,
    this.extraAction,
  });

  final int length;
  final ValueChanged<String> onCompleted;
  final String? title;
  final String? errorText;
  final bool enabled;

  /// Optional button shown bottom-left (e.g. biometrics).
  final Widget? extraAction;

  @override
  State<PinPad> createState() => PinPadState();
}

class PinPadState extends State<PinPad> {
  String _value = '';

  void clear() => setState(() => _value = '');

  void _press(String digit) {
    if (!widget.enabled || _value.length >= widget.length) return;
    HapticFeedback.selectionClick();
    setState(() => _value += digit);
    if (_value.length == widget.length) {
      final pin = _value;
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        if (mounted) widget.onCompleted(pin);
      });
    }
  }

  void _backspace() {
    if (_value.isEmpty) return;
    setState(() => _value = _value.substring(0, _value.length - 1));
  }

  @override
  void didUpdateWidget(PinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.length != widget.length) _value = '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.title != null) ...[
          Text(widget.title!, style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.lg),
        ],
        Semantics(
          label: '${_value.length} / ${widget.length}',
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    margin: const EdgeInsets.symmetric(horizontal: Space.sm),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _value.length ? scheme.primary : Colors.transparent,
                      border: Border.all(color: scheme.primary, width: 2),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: Center(
            child: widget.errorText == null
                ? null
                : Text(widget.errorText!, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error)),
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 280,
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: Space.md,
              crossAxisSpacing: Space.md,
              childAspectRatio: 1.4,
              children: [
                for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9']) _key(d),
                widget.extraAction ?? const SizedBox.shrink(),
                _key('0'),
                IconButton(
                  onPressed: widget.enabled ? _backspace : null,
                  icon: const Icon(Icons.backspace_outlined),
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _key(String digit) {
    return TextButton(
      key: ValueKey('pin-$digit'),
      onPressed: widget.enabled ? () => _press(digit) : null,
      style: TextButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: Theme.of(context).textTheme.headlineSmall,
      ),
      child: Text(digit),
    );
  }
}

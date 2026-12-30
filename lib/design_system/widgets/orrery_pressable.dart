import 'package:material_ui/material_ui.dart';

import '../tokens/orrery_tokens.dart';

/// A token-driven press surface with an interruptible scale response (100 ms
/// press in, 150 ms recovery). Reduced motion removes the scale animation.
class OrreryPressable extends StatefulWidget {
  const OrreryPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.button = true,
    this.pressedScale = OrreryMotion.pressScale,
    this.behavior = HitTestBehavior.opaque,
    this.enabled = true,
    this.focusNode,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final bool button;
  final double pressedScale;
  final HitTestBehavior behavior;
  final bool enabled;
  final FocusNode? focusNode;

  @override
  State<OrreryPressable> createState() => _OrreryPressableState();
}

class _OrreryPressableState extends State<OrreryPressable> {
  bool _pressed = false;

  @override
  void didUpdateWidget(covariant OrreryPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pressed) _pressed = false;
  }

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool active = widget.enabled && widget.onTap != null;
    return Semantics(
      button: widget.button,
      enabled: active,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _pressed && active ? widget.pressedScale : 1,
        duration: OrreryMotion.of(
          context,
          _pressed ? OrreryMotion.press : OrreryMotion.fast,
        ),
        curve: _pressed
            ? OrreryMotion.enterCurve
            : (OrreryMotion.reduced(context)
                  ? Curves.linear
                  : Curves.easeOutBack),
        child: GestureDetector(
          behavior: widget.behavior,
          excludeFromSemantics: true,
          onTapDown: active ? (_) => _setPressed(true) : null,
          onTapUp: active
              ? (_) {
                  _setPressed(false);
                  widget.onTap?.call();
                }
              : null,
          onTapCancel: active ? () => _setPressed(false) : null,
          onLongPress: active ? widget.onLongPress : null,
          child: widget.child,
        ),
      ),
    );
  }
}

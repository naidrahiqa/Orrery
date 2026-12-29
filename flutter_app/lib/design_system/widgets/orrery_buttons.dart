import 'package:material_ui/material_ui.dart';

import '../tokens/orrery_colors.dart';
import '../tokens/orrery_tokens.dart';
import '../tokens/orrery_typography.dart';
import 'orrery_pressable.dart';

/// 48dp circular icon button used across headers and rows.
class OrreryIconButton extends StatelessWidget {
  const OrreryIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.label,
    this.background,
    this.foreground,
    this.size = 48,
    this.iconSize = 22,
    this.showBadgeDot = false,
    this.enabled = true,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final Color? background;
  final Color? foreground;
  final double size;
  final double iconSize;
  final bool showBadgeDot;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color bg = background ?? colors.soft;
    final Color fg = enabled
        ? (foreground ?? colors.ink)
        : colors.muted.withValues(alpha: 0.65);
    return Tooltip(
      message: label,
      child: OrreryPressable(
        onTap: enabled ? onTap : null,
        semanticLabel: label,
        enabled: enabled,
        focusNode: null,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Center(
                  child: Icon(icon, size: iconSize, color: fg),
                ),
              ),
              if (showBadgeDot)
                Positioned(
                  right: size * 0.2,
                  top: size * 0.2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.brand,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.bg, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Primary pill button with a loading state. Wraps the text at large scale
/// instead of clipping.
class OrreryPrimaryButton extends StatelessWidget {
  const OrreryPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.expanded = true,
    this.background,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool expanded;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool enabled = onPressed != null && !busy;
    final Color bg = enabled ? (background ?? colors.brand) : colors.disabled;
    final Color fg = enabled ? (foreground ?? colors.onBrand) : colors.muted;
    final Widget content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: AnimatedContainer(
        duration: OrreryMotion.of(context, OrreryMotion.fast),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (busy)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
              )
            else if (icon != null)
              Icon(icon, size: 20, color: fg),
            if (busy || icon != null) const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: OrreryTypography.button(fg),
              ),
            ),
          ],
        ),
      ),
    );
    return OrreryPressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      enabled: enabled,
      child: content,
    );
  }
}

/// Secondary tonal button used for non-destructive alternate actions.
class OrrerySecondaryButton extends StatelessWidget {
  const OrrerySecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.foreground,
    this.background,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color fg = onPressed == null
        ? colors.muted
        : (foreground ?? colors.brand);
    final Color bg = onPressed == null
        ? colors.soft
        : (background ?? colors.tint);
    return OrreryPressable(
      onTap: onPressed,
      semanticLabel: label,
      enabled: onPressed != null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: OrreryTypography.button(fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
    final Color bg = enabled ? (background ?? colors.soft) : colors.disabled;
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
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.65),
                    width: 1,
                  ),
                ),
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

/// Shared pill geometry for the primary and secondary full-size buttons so
/// every action in the app has the same height, radius and label rhythm.
class _ButtonShell extends StatelessWidget {
  const _ButtonShell({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.expanded,
    required this.busy,
    this.enabled = true,
    this.elevated = false,
    this.horizontalPadding = 22,
  });

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final bool expanded;
  final bool busy;
  final bool enabled;
  final bool elevated;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return AnimatedContainer(
      duration: OrreryMotion.of(context, OrreryMotion.fast),
      constraints: const BoxConstraints(minHeight: 54),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: OrreryRadius.pillShape,
        boxShadow: elevated && enabled
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (busy)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: foreground,
              ),
            )
          else if (icon != null)
            Icon(icon, size: 20, color: foreground),
          if (busy || icon != null) const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: OrreryTypography.button(foreground),
            ),
          ),
        ],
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
    return OrreryPressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      enabled: enabled,
      child: _ButtonShell(
        label: label,
        icon: icon,
        background: bg,
        foreground: fg,
        expanded: expanded,
        busy: busy,
        enabled: enabled,
        elevated: background == null,
        horizontalPadding: 24,
      ),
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
    final bool enabled = onPressed != null;
    final Color fg = enabled ? (foreground ?? colors.brand) : colors.muted;
    final Color bg = enabled ? (background ?? colors.tint) : colors.disabled;
    return OrreryPressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      enabled: enabled,
      child: _ButtonShell(
        label: label,
        icon: icon,
        background: bg,
        foreground: fg,
        expanded: expanded,
        busy: false,
        enabled: enabled,
      ),
    );
  }
}

/// Low-emphasis text action used beside a primary button in dialogs and
/// headers. Keeps a comfortable 44dp touch target without a filled surface.
class OrreryGhostButton extends StatelessWidget {
  const OrreryGhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool enabled = onPressed != null;
    final Color fg = enabled ? colors.brand : colors.muted;
    return OrreryPressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      enabled: enabled,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: OrreryTypography.label(fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

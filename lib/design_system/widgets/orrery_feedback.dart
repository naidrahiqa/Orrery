import 'package:material_ui/material_ui.dart';

import '../icons/orrery_symbols.dart';

import '../tokens/orrery_colors.dart';
import '../tokens/orrery_tokens.dart';
import '../tokens/orrery_typography.dart';

/// Shared V4 dialog shell. It stays scrollable, wraps actions, and lifts
/// itself above the system keyboard.
class OrreryDialog extends StatelessWidget {
  const OrreryDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.icon,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final MediaQueryData media = MediaQuery.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        24 + media.viewInsets.bottom,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Material(
          color: colors.surface,
          borderRadius: const BorderRadius.all(
            Radius.circular(OrreryRadius.xxl),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.tint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 21, color: colors.brand),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: OrreryTypography.sectionTitle(colors.ink),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                child,
                if (actions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet frame used inside [showOrrerySheet]. It provides the
/// drag handle, title row with a close button, and a scrollable body.
class OrrerySheetFrame extends StatelessWidget {
  const OrrerySheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.closeLabel,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final String? closeLabel;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 10),
        Center(
          child: Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: colors.outline,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: OrreryTypography.sheetTitle(colors.ink),
                  ),
                ),
              ),
              ?trailing,
              if (onClose != null)
                OrrerySheetCloseButton(
                  label: closeLabel ?? '',
                  onTap: onClose!,
                ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(padding: padding, child: child),
        ),
      ],
    );
  }
}

class OrrerySheetCloseButton extends StatelessWidget {
  const OrrerySheetCloseButton({
    super.key,
    required this.onTap,
    required this.label,
  });

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.soft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              OrrerySymbols.close_rounded,
              color: colors.ink,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showOrrerySheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final OrreryColors colors = context.colors;
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    backgroundColor: Colors.transparent,
    barrierColor: colors.scrim,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (BuildContext sheetContext) {
      final MediaQueryData media = MediaQuery.of(sheetContext);
      final double available = media.size.height - media.viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: available * 0.92 < 240 ? 240 : available * 0.92,
          ),
          child: Material(
            color: sheetContext.colors.surface,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(OrreryRadius.sheet),
            child: SafeArea(top: false, child: builder(sheetContext)),
          ),
        ),
      );
    },
  );
}

/// Floating snack bar that clears the bottom navigation pill unless the
/// caller is on a full-screen route without the nav.
void showOrrerySnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  bool aboveNav = true,
  Duration duration = const Duration(seconds: 4),
  ScaffoldMessengerState? messenger,
}) {
  final ScaffoldMessengerState? target =
      messenger ?? ScaffoldMessenger.maybeOf(context);
  if (target == null) return;
  final double safeBottom = MediaQuery.paddingOf(context).bottom;
  final double bottom = aboveNav
      ? OrreryLayout.bottomClearance(context)
      : 16 + safeBottom;
  target
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottom),
        content: Text(message),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(label: actionLabel, onPressed: onAction)
            : null,
      ),
    );
}

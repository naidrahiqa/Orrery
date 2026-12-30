import 'package:material_ui/material_ui.dart';

import '../icons/orrery_symbols.dart';

import '../tokens/orrery_colors.dart';
import '../tokens/orrery_typography.dart';
import 'orrery_pressable.dart';

/// Custom numeric keypad shared by the composer and transfer screens. Keeping
/// keys at stable sizes avoids the system keyboard jumping over the form.
class OrreryKeypad extends StatelessWidget {
  const OrreryKeypad({
    super.key,
    required this.keyHeight,
    required this.onKey,
    required this.onDelete,
    required this.deleteLabel,
    this.enabled = true,
  });

  final double keyHeight;
  final ValueChanged<String> onKey;
  final VoidCallback onDelete;
  final String deleteLabel;
  final bool enabled;

  static const List<List<String>> rows = <List<String>>[
    <String>['1', '2', '3'],
    <String>['4', '5', '6'],
    <String>['7', '8', '9'],
    <String>['00', '0', 'delete'],
  ];

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int r = 0; r < rows.length; r++)
          Padding(
            padding: EdgeInsets.only(bottom: r == rows.length - 1 ? 0 : 8),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < rows[r].length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: keyHeight,
                      child: _KeypadKey(
                        key: ValueKey<String>('keypad-${rows[r][i]}'),
                        semanticLabel: rows[r][i] == 'delete'
                            ? deleteLabel
                            : rows[r][i],
                        onTap: !enabled
                            ? null
                            : rows[r][i] == 'delete'
                            ? onDelete
                            : () => onKey(rows[r][i]),
                        child: rows[r][i] == 'delete'
                            ? Icon(
                                OrrerySymbols.backspace_rounded,
                                size: 22,
                                color: colors.ink,
                              )
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  rows[r][i],
                                  style: OrreryTypography.keypad(colors.ink),
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _KeypadKey extends StatelessWidget {
  const _KeypadKey({
    super.key,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
  });

  final String semanticLabel;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool enabled = onTap != null;
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      enabled: enabled,
      pressedScale: 0.94,
      child: Container(
        decoration: BoxDecoration(
          color: enabled ? colors.soft : colors.disabled,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.outline.withValues(alpha: 0.7)),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

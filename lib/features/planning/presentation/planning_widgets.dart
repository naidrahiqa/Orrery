import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/domain/ledger_math.dart';
import 'planning_labels.dart';

/// Four-swatch color picker shared by savings goals and habits.
class PlanColorPicker extends StatelessWidget {
  const PlanColorPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.keyPrefix,
  });

  final String selected;
  final ValueChanged<String> onChanged;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        for (final String key in walletColorKeys)
          _ColorSwatch(
            key: ValueKey<String>('$keyPrefix-$key'),
            color: colors.walletColor(key),
            label: walletColorLabel(l10n, key),
            selected: selected == key,
            onTap: () => onChanged(key),
          ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: OrreryMotion.of(context, OrreryMotion.fast),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? colors.ink : colors.surface,
                width: selected ? 3 : 2,
              ),
            ),
            child: selected
                ? Icon(
                    OrrerySymbols.check_rounded,
                    color: colors.onWallet,
                    size: 20,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Small tinted circular icon used in planning cards and summaries.
class PlanIconBadge extends StatelessWidget {
  const PlanIconBadge({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 40,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.52, color: foreground),
    );
  }
}

/// One-line helper for dialogs that show a live amount preview.
class PlanPreviewAmount extends StatelessWidget {
  const PlanPreviewAmount({
    super.key,
    required this.minorUnits,
    required this.languageCode,
    this.showPlus = false,
  });

  final int minorUnits;
  final String languageCode;
  final bool showPlus;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    if (minorUnits == 0) return const SizedBox.shrink();
    return Text(
      Money.format(minorUnits, languageCode, showPlus: showPlus),
      style: OrreryTypography.amountSmall(
        minorUnits < 0 ? colors.bad : colors.brand,
      ),
    );
  }
}

/// True on narrow screens or at 2× text, where cards stack trailing metadata
/// under the main details instead of squeezing it beside them.
bool planStackedLayout(BuildContext context) {
  final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;
  return factor >= 1.45 || MediaQuery.sizeOf(context).width < 340;
}

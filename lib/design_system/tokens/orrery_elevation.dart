import 'package:material_ui/material_ui.dart';

import 'orrery_colors.dart';

abstract final class OrreryElevation {
  static const double cardBlur = 22;
  static const double cardY = 8;
  static const double navBlur = 28;
  static const double navY = 12;
  static const double sheetBlur = 36;
  static const double sheetY = 14;

  static List<BoxShadow> card(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return <BoxShadow>[
      BoxShadow(
        color: colors.shadow,
        blurRadius: dark ? cardBlur + 6 : cardBlur,
        offset: Offset(0, dark ? cardY + 2 : cardY),
      ),
    ];
  }

  static List<BoxShadow> nav(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return <BoxShadow>[
      BoxShadow(
        color: colors.shadow,
        blurRadius: dark ? navBlur + 8 : navBlur,
        offset: Offset(0, dark ? navY + 4 : navY),
      ),
    ];
  }

  static List<BoxShadow> sheet(BuildContext context) {
    final OrreryColors colors = context.colors;
    return <BoxShadow>[
      BoxShadow(
        color: colors.shadow,
        blurRadius: sheetBlur,
        offset: const Offset(0, -sheetY),
      ),
    ];
  }
}

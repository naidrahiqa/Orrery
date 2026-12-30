import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../design_system/tokens/orrery_colors.dart';

IconData billIcon(String key) {
  switch (key) {
    case 'home':
      return OrrerySymbols.home_rounded;
    case 'wifi':
      return OrrerySymbols.wifi_rounded;
    case 'zap':
      return OrrerySymbols.bolt_rounded;
    case 'phone':
      return OrrerySymbols.phone_android_rounded;
    case 'water':
      return OrrerySymbols.water_drop_rounded;
    case 'receipt':
    default:
      return OrrerySymbols.receipt_long_rounded;
  }
}

IconData wishlistIcon(String key) {
  switch (key) {
    case 'footprints':
      return OrrerySymbols.directions_run_rounded;
    case 'headphones':
      return OrrerySymbols.headphones_rounded;
    case 'shopping':
    default:
      return OrrerySymbols.shopping_bag_rounded;
  }
}

IconData focusIcon(String key) {
  switch (key) {
    case 'book':
      return OrrerySymbols.menu_book_rounded;
    case 'edit':
      return OrrerySymbols.edit_rounded;
    case 'timer':
    default:
      return OrrerySymbols.timer_rounded;
  }
}

({Color foreground, Color background}) budgetCategoryColors(
  OrreryColors colors,
  String category,
) {
  switch (category) {
    case 'cat_food':
      return (foreground: colors.bad, background: colors.peach);
    case 'cat_transport':
      return (foreground: colors.brand, background: colors.sky);
    case 'cat_home':
      return (foreground: colors.good, background: colors.mint);
    case 'cat_health':
      return (foreground: colors.bad, background: colors.peach);
    case 'cat_fun':
      return (foreground: colors.brand, background: colors.tint);
    case 'cat_shopping':
      return (foreground: colors.warn, background: colors.soft);
    case 'cat_bills':
      return (foreground: colors.brand, background: colors.tint);
    case 'cat_other':
    default:
      return (foreground: colors.muted, background: colors.soft);
  }
}

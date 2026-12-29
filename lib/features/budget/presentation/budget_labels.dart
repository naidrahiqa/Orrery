import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens/orrery_colors.dart';

IconData billIcon(String key) {
  switch (key) {
    case 'home':
      return Icons.home_rounded;
    case 'wifi':
      return Icons.wifi_rounded;
    case 'zap':
      return Icons.bolt_rounded;
    case 'phone':
      return Icons.phone_android_rounded;
    case 'water':
      return Icons.water_drop_rounded;
    case 'receipt':
    default:
      return Icons.receipt_long_rounded;
  }
}

IconData wishlistIcon(String key) {
  switch (key) {
    case 'footprints':
      return Icons.directions_run_rounded;
    case 'headphones':
      return Icons.headphones_rounded;
    case 'shopping':
    default:
      return Icons.shopping_bag_rounded;
  }
}

IconData focusIcon(String key) {
  switch (key) {
    case 'book':
      return Icons.menu_book_rounded;
    case 'edit':
      return Icons.edit_rounded;
    case 'timer':
    default:
      return Icons.timer_rounded;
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

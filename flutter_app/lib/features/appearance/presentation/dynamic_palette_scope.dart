import 'package:material_ui/material_ui.dart';

/// Exposes the device's Material You palette support to descendants such as
/// the Appearance screen. When the platform has no dynamic palette (or it has
/// not loaded yet), [supported] is false and the toggle is disabled with an
/// honest explanation.
class DynamicPaletteScope extends InheritedWidget {
  const DynamicPaletteScope({
    super.key,
    required this.supported,
    required this.light,
    required this.dark,
    required super.child,
  });

  final bool supported;
  final ColorScheme? light;
  final ColorScheme? dark;

  static DynamicPaletteScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DynamicPaletteScope>();

  static bool supportedOf(BuildContext context) =>
      maybeOf(context)?.supported ?? false;

  @override
  bool updateShouldNotify(DynamicPaletteScope oldWidget) =>
      oldWidget.supported != supported ||
      oldWidget.light != light ||
      oldWidget.dark != dark;
}

import 'package:material_ui/material_ui.dart';

/// Type tokens for Orrery V4. Headings, display copy and amounts use Roboto
/// Flex with optical styling; body and controls use Roboto. Monetary values
/// enable tabular figures so digits stay aligned in lists, charts and totals.
abstract final class OrreryTypography {
  static const String bodyFamily = 'Roboto';
  static const String headingFamily = 'Roboto Flex';

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle _greeting = TextStyle(
    fontFamily: headingFamily,
    fontSize: 27,
    fontWeight: FontWeight.w700,
    height: 1.23,
  );
  static const TextStyle _screenTitle = TextStyle(
    fontFamily: headingFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.23,
    letterSpacing: -0.8,
  );
  static const TextStyle _sheetTitle = TextStyle(
    fontFamily: headingFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.23,
    letterSpacing: -0.4,
  );
  static const TextStyle _sectionTitle = TextStyle(
    fontFamily: headingFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.23,
  );
  static const TextStyle _cardTitle = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.05,
  );
  static const TextStyle _body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
    letterSpacing: 0.05,
  );
  static const TextStyle _bodyStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0.05,
  );
  static const TextStyle _bodySmall = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0.12,
  );
  static const TextStyle _label = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0.14,
  );
  static const TextStyle _labelSmall = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.12,
  );
  static const TextStyle _caption = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.25,
    letterSpacing: 0.18,
  );
  static const TextStyle _button = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.23,
    letterSpacing: 0.05,
  );
  static const TextStyle _navLabel = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.05,
  );
  static const TextStyle _heroAmount = TextStyle(
    fontFamily: headingFamily,
    fontSize: 41,
    fontWeight: FontWeight.w600,
    height: 1.23,
    letterSpacing: -1.025,
    fontFeatures: _tabular,
  );
  static const TextStyle _balanceLarge = TextStyle(
    fontFamily: headingFamily,
    fontSize: 40,
    fontWeight: FontWeight.w600,
    height: 1.23,
    letterSpacing: -1.0,
    fontFeatures: _tabular,
  );
  static const TextStyle _amountLarge = TextStyle(
    fontFamily: headingFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.23,
    fontFeatures: _tabular,
  );
  static const TextStyle _amountMedium = TextStyle(
    fontFamily: headingFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.23,
    fontFeatures: _tabular,
  );
  static const TextStyle _amountSmall = TextStyle(
    fontFamily: headingFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.23,
    fontFeatures: _tabular,
  );
  static const TextStyle _composerAmount = TextStyle(
    fontFamily: headingFamily,
    fontSize: 40,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.9,
    fontFeatures: _tabular,
  );
  static const TextStyle _keypad = TextStyle(
    fontFamily: headingFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: _tabular,
  );

  static TextStyle greeting(Color color) => _greeting.copyWith(color: color);
  static TextStyle screenTitle(Color color) =>
      _screenTitle.copyWith(color: color);
  static TextStyle sheetTitle(Color color) =>
      _sheetTitle.copyWith(color: color);
  static TextStyle sectionTitle(Color color) =>
      _sectionTitle.copyWith(color: color);
  static TextStyle cardTitle(Color color) => _cardTitle.copyWith(color: color);
  static TextStyle body(Color color) => _body.copyWith(color: color);
  static TextStyle bodyStrong(Color color) =>
      _bodyStrong.copyWith(color: color);
  static TextStyle bodySmall(Color color) => _bodySmall.copyWith(color: color);
  static TextStyle label(Color color) => _label.copyWith(color: color);
  static TextStyle labelSmall(Color color) =>
      _labelSmall.copyWith(color: color);
  static TextStyle caption(Color color) => _caption.copyWith(color: color);
  static TextStyle button(Color color) => _button.copyWith(color: color);
  static TextStyle navLabel(Color color) => _navLabel.copyWith(color: color);
  static TextStyle heroAmount(Color color) =>
      _heroAmount.copyWith(color: color);
  static TextStyle balanceLarge(Color color) =>
      _balanceLarge.copyWith(color: color);
  static TextStyle amountLarge(Color color) =>
      _amountLarge.copyWith(color: color);
  static TextStyle amountMedium(Color color) =>
      _amountMedium.copyWith(color: color);
  static TextStyle amountSmall(Color color) =>
      _amountSmall.copyWith(color: color);
  static TextStyle composerAmount(Color color) =>
      _composerAmount.copyWith(color: color);
  static TextStyle keypad(Color color) => _keypad.copyWith(color: color);

  static TextTheme textTheme(Color ink, Color muted) {
    return TextTheme(
      displayLarge: _balanceLarge.copyWith(color: ink),
      displayMedium: _heroAmount.copyWith(color: ink),
      displaySmall: _screenTitle.copyWith(color: ink),
      headlineLarge: _screenTitle.copyWith(color: ink),
      headlineMedium: _sheetTitle.copyWith(color: ink),
      headlineSmall: _greeting.copyWith(color: ink),
      titleLarge: _sectionTitle.copyWith(color: ink),
      titleMedium: _cardTitle.copyWith(color: ink),
      titleSmall: _label.copyWith(color: ink),
      bodyLarge: _body.copyWith(color: ink),
      bodyMedium: _bodySmall.copyWith(color: ink),
      bodySmall: _labelSmall.copyWith(color: muted),
      labelLarge: _button.copyWith(color: ink),
      labelMedium: _label.copyWith(color: ink),
      labelSmall: _caption.copyWith(color: muted),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('onboarding demo lands on home with seeded values', (
    WidgetTester tester,
  ) async {
    await pumpOrrery(tester);
    expect(find.text('One place for your money and time.'), findsOneWidget);
    await onboardDemo(tester);
    expect(find.text('Available today'), findsOneWidget);
    expect(find.text('IDR 92,000'), findsOneWidget);
    expect(find.text('IDR 12,480,000'), findsWidgets);
  });
}

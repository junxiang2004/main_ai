import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fr/main.dart' as app;
import 'package:fr/pages/account_pages.dart';
import 'package:fr/shared/main_share.dart';

void main() {
  testWidgets('Jong navigation works and teammate destinations remain blank', (
    tester,
  ) async {
    await app.main();
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    for (final label in ['Sales', 'Stock']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).body,
        isA<SizedBox>(),
      );
    }
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    for (final label in [
      'Product costing',
      'Event finances',
      'Financial records',
      'Performance',
      'Compare events',
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).body,
        isA<SizedBox>(),
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('MYR'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI insights'));
    await tester.pumpAndSettle();
    expect(find.text('AI is not connected yet.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
  });
  test('AI remains a reserved interface', () async {
    await expectLater(
      const AiService().analyze([]),
      throwsA(isA<UnimplementedError>()),
    );
  });
}

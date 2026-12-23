import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usaha_sapi_baru/data/app_store.dart';
import 'package:usaha_sapi_baru/main.dart';

void main() {
  tearDown(() async {
    await AppStore.instance.logout();
  });

  testWidgets('App shows login screen before dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const SapiBaruApp());
    await tester.pumpAndSettle();

    expect(find.text('Usaha Sapi Baru'), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Beranda'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Username / Email'), 'admin');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsWidgets);
    expect(AppStore.instance.cows, isNotEmpty);

    await AppStore.instance.logout();
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsNothing);
    expect(AppStore.instance.cows, isEmpty);
    expect(AppStore.instance.txs, isEmpty);
  });
}

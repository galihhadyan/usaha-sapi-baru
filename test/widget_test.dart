import 'package:flutter_test/flutter_test.dart';
import 'package:usaha_sapi_baru/main.dart';

void main() {
  testWidgets('App renders dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const SapiBaruApp());
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Usaha Sapi Baru'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_mobile/main.dart';

void main() {
  testWidgets('login screen can switch to account registration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ReservasiApp());

    expect(find.text('Senang bertemu lagi'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Mulai petualanganmu'), findsOneWidget);
    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(find.text('Buat akun'), findsOneWidget);
  });
}

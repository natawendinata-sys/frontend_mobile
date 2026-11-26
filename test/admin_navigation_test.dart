import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:frontend_mobile/screens/admin_dashboard.dart';

void main() {
  testWidgets('admin menu changes section without leaving dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AdminDashboard(saatLogout: _noop)),
    );

    await tester.tap(find.byTooltip('Buka Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kategori').last);
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboard), findsOneWidget);
    expect(find.text('Kategori'), findsWidgets);
    expect(find.text('Tambah Kategori'), findsOneWidget);

    await tester.tap(find.byTooltip('Menu Samping'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Destinasi').last);
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboard), findsOneWidget);
    expect(find.text('Destinasi'), findsWidgets);
    expect(find.text('Tambah Destinasi'), findsOneWidget);
  });
}

void _noop() {}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rekam_medis_drirwan/widgets/allergy_alert_banner.dart';

void main() {
  testWidgets('shows the allergy warning and patient allergy', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AllergyAlertBanner(riwayatAlergi: 'Alergi obat'),
        ),
      ),
    );

    expect(find.text('PERINGATAN: RIWAYAT ALERGI PASIEN'), findsOneWidget);
    expect(find.text('Alergi obat'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('hides the warning when the patient has no allergies', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AllergyAlertBanner(riwayatAlergi: 'Tidak ada'),
        ),
      ),
    );

    expect(find.text('PERINGATAN: RIWAYAT ALERGI PASIEN'), findsNothing);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });
}

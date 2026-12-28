import 'package:dauphine_campus/app_state.dart';
import 'package:dauphine_campus/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('les trois onglets s\'affichent', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    await tester.pumpWidget(DauphineApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Emploi du temps'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.directions_run_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Créneaux sport'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bedtime_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Ce soir, couche-toi vers'), findsOneWidget);
  });
}

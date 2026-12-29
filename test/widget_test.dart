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

  Future<AppState> openMenuItem(WidgetTester tester, String item) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    await tester.pumpWidget(DauphineApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item));
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('« Tout effacer » vide tout, même après relance', (tester) async {
    final state = await openMenuItem(tester, 'Tout effacer');
    expect(state.courses, isNotEmpty, reason: 'rien avant la confirmation');

    await tester.tap(find.text('Effacer'));
    await tester.pumpAndSettle();
    expect(state.courses, isEmpty);
    expect(state.sleepEntries, isEmpty);
    expect(find.text('Aucun cours ce jour-là'), findsOneWidget);

    final relaunched = AppState();
    await relaunched.load();
    expect(relaunched.courses, isEmpty);
    expect(relaunched.sleepEntries, isEmpty);

    // Les deux autres onglets s'affichent aussi sans aucune donnée.
    await tester.tap(find.byIcon(Icons.directions_run_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Créneaux sport'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bedtime_outlined));
    await tester.pumpAndSettle();
    expect(
        find.text('Aucune nuit enregistrée pour le moment.'), findsOneWidget);
  });

  testWidgets('« Annuler » ne supprime rien', (tester) async {
    final state = await openMenuItem(tester, 'Tout effacer');
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(state.courses, isNotEmpty);
    expect(state.sleepEntries, isNotEmpty);
  });
}

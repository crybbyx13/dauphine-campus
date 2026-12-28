import 'package:dauphine_campus/logic/planner.dart';
import 'package:dauphine_campus/models.dart';
import 'package:flutter_test/flutter_test.dart';

Course _c(int day, int start, int end) => Course(
      id: '$day-$start',
      title: 'Cours',
      weekday: day,
      start: start,
      end: end,
    );

void main() {
  group('freeSlots', () {
    test('journée vide = un seul grand créneau', () {
      final slots = freeSlots([], 1);
      expect(slots, hasLength(1));
      expect(slots.first.start, 7 * 60 + 30);
      expect(slots.first.end, 21 * 60);
    });

    test('les cours et la marge de 20 min sont exclus', () {
      final slots = freeSlots([_c(1, 10 * 60, 12 * 60)], 1);
      expect(slots, hasLength(2));
      expect(slots[0].end, 9 * 60 + 40);
      expect(slots[1].start, 12 * 60 + 20);
    });

    test('ignore les cours des autres jours', () {
      expect(freeSlots([_c(2, 10 * 60, 12 * 60)], 1), hasLength(1));
    });
  });

  group('suggestWeek', () {
    test('une suggestion par jour du lundi au samedi', () {
      final s = suggestWeek([]);
      expect(s.map((e) => e.weekday), [1, 2, 3, 4, 5, 6]);
    });

    test('privilégie la fin de journée (18 h) quand c\'est libre', () {
      final s = suggestWeek([_c(1, 8 * 60, 12 * 60)]);
      expect(s.first.start, 18 * 60);
    });

    test('nuit courte => activité douce pour aujourd\'hui seulement', () {
      final s = suggestWeek([], lastSleepHours: 5, today: 2);
      expect(s[1].activity.intensity, Intensity.douce);
      expect(s[0].activity.intensity, isNot(Intensity.douce));
    });

    test('pas de suggestion qui chevauche un cours', () {
      final courses = [_c(1, 8 * 60, 20 * 60)];
      final monday = suggestWeek(courses).where((e) => e.weekday == 1);
      expect(monday, isEmpty);
    });
  });

  group('bedtimeFor', () {
    test('cours à 8h30 => réveil 7h00, coucher 23h00', () {
      final a = bedtimeFor([_c(3, 8 * 60 + 30, 10 * 60)], 3);
      expect(a.wakeTime, 7 * 60);
      expect(a.bedtime, 23 * 60);
    });

    test('pas de cours => réveil 9h00, coucher 1h00', () {
      final a = bedtimeFor([], 7);
      expect(a.wakeTime, 9 * 60);
      expect(a.bedtime, 60);
    });
  });

  test('durée d\'une nuit qui passe minuit', () {
    final e = SleepEntry(
        date: DateTime(2026, 1, 1), bedtime: 23 * 60 + 30, wakeTime: 7 * 60);
    expect(e.durationMinutes, 7 * 60 + 30);
  });
}

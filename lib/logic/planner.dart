import 'dart:math';

import 'package:flutter/material.dart' show IconData, Icons;

import '../models.dart';

enum Intensity { douce, moderee, intense }

class SportActivity {
  const SportActivity(
      this.name, this.icon, this.minutes, this.intensity, this.where);
  final String name;
  final IconData icon;
  final int minutes;
  final Intensity intensity;
  final String where;
}

const sportActivities = [
  SportActivity('Footing', Icons.directions_run, 45, Intensity.intense,
      'Bois de Boulogne, juste à côté du campus'),
  SportActivity('Musculation', Icons.fitness_center, 60, Intensity.intense, 'Salle de sport'),
  SportActivity('Natation', Icons.pool, 60, Intensity.moderee, 'Piscine'),
  SportActivity('Sport collectif', Icons.sports_soccer, 90, Intensity.moderee,
      'Foot, basket ou volley entre amis'),
  SportActivity(
      'Vélo', Icons.directions_bike, 45, Intensity.moderee, 'Tour du Bois de Boulogne'),
  SportActivity(
      'Yoga / étirements', Icons.self_improvement, 30, Intensity.douce, 'Chez toi, au calme'),
  SportActivity('Marche rapide', Icons.directions_walk, 30, Intensity.douce, 'Bois de Boulogne'),
];

class FreeSlot {
  const FreeSlot(this.weekday, this.start, this.end);
  final int weekday;
  final int start;
  final int end;
  int get length => end - start;
}

class SportSuggestion {
  const SportSuggestion({
    required this.weekday,
    required this.start,
    required this.end,
    required this.activity,
    required this.reason,
  });
  final int weekday;
  final int start;
  final int end;
  final SportActivity activity;
  final String reason;
}

/// Créneaux libres d'une journée, avec une marge [buffer] avant et après
/// chaque cours (trajet, vestiaire…).
List<FreeSlot> freeSlots(
  List<Course> courses,
  int weekday, {
  int dayStart = 7 * 60 + 30,
  int dayEnd = 21 * 60,
  int buffer = 20,
}) {
  final day = courses.where((c) => c.weekday == weekday).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  final slots = <FreeSlot>[];
  var cursor = dayStart;
  for (final c in day) {
    final gapEnd = min(c.start - buffer, dayEnd);
    if (gapEnd > cursor) slots.add(FreeSlot(weekday, cursor, gapEnd));
    cursor = max(cursor, c.end + buffer);
  }
  if (dayEnd > cursor) slots.add(FreeSlot(weekday, cursor, dayEnd));
  return slots;
}

/// Plus le score est haut, meilleur est l'horaire pour faire du sport.
int _timeScore(int start) {
  if (start >= 17 * 60 && start <= 19 * 60 + 30) return 3; // fin de journée
  if (start >= 7 * 60 && start < 9 * 60) return 2; // tôt le matin
  if (start >= 15 * 60 && start < 17 * 60) return 2;
  if (start >= 12 * 60 && start < 14 * 60) return 0; // digestion
  if (start > 19 * 60 + 30) return 0; // trop proche du coucher
  return 1;
}

/// Une suggestion par jour (lundi → samedi ; le dimanche reste un jour de repos).
///
/// Si la dernière nuit a été courte (< 6 h 30), la suggestion du jour
/// [today] passe sur une activité douce.
List<SportSuggestion> suggestWeek(
  List<Course> courses, {
  double? lastSleepHours,
  int? today,
}) {
  final result = <SportSuggestion>[];
  for (var weekday = 1; weekday <= 6; weekday++) {
    final tired =
        weekday == today && lastSleepHours != null && lastSleepHours < 6.5;
    final allowed = sportActivities
        .where((a) => tired
            ? a.intensity == Intensity.douce
            : a.intensity != Intensity.douce)
        .toList();

    SportSuggestion? best;
    var bestScore = -1;
    for (final slot in freeSlots(courses, weekday)) {
      final fitting = allowed.where((a) => a.minutes <= slot.length).toList();
      if (fitting.isEmpty) continue;
      // On varie l'activité selon le jour.
      final activity = fitting[weekday % fitting.length];

      // Heures de début candidates : début du créneau, ou 18 h si possible.
      final candidates = <int>{slot.start};
      if (slot.start < 18 * 60 && 18 * 60 + activity.minutes <= slot.end) {
        candidates.add(18 * 60);
      }
      for (final start in candidates) {
        final score = _timeScore(start);
        if (score > bestScore) {
          bestScore = score;
          best = SportSuggestion(
            weekday: weekday,
            start: start,
            end: start + activity.minutes,
            activity: activity,
            reason: tired
                ? 'Nuit courte (${lastSleepHours.toStringAsFixed(1)} h) : '
                    'séance douce pour récupérer.'
                : 'Tu es libre de ${formatTime(slot.start)} à '
                    '${formatTime(slot.end)}.',
          );
        }
      }
    }
    if (best != null) result.add(best);
  }
  return result;
}

class BedtimeAdvice {
  const BedtimeAdvice(this.bedtime, this.wakeTime, this.reason);
  final int bedtime;
  final int wakeTime;
  final String reason;
}

/// Heure de coucher conseillée pour dormir [targetSleep] minutes, en se
/// réveillant [prep] minutes avant le premier cours du lendemain.
BedtimeAdvice bedtimeFor(
  List<Course> courses,
  int tomorrowWeekday, {
  int targetSleep = 8 * 60,
  int prep = 90,
}) {
  final tomorrow = courses.where((c) => c.weekday == tomorrowWeekday).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  final int wake;
  final String reason;
  if (tomorrow.isEmpty) {
    wake = 9 * 60;
    reason = 'Pas de cours demain : garde quand même un rythme régulier.';
  } else {
    final first = tomorrow.first;
    wake = first.start - prep;
    reason = 'Premier cours demain à ${formatTime(first.start)} '
        '(${first.title}).';
  }
  return BedtimeAdvice((wake - targetSleep) % 1440, wake, reason);
}

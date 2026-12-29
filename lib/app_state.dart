import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'sample_data.dart';

/// État global de l'appli, sauvegardé localement sur le téléphone.
class AppState extends ChangeNotifier {
  static const _coursesKey = 'courses_v1';
  static const _sleepKey = 'sleep_v1';

  SharedPreferences? _prefs;
  List<Course> _courses = [];
  List<SleepEntry> _sleep = [];

  List<Course> get courses => List.unmodifiable(_courses);

  /// Nuits triées de la plus récente à la plus ancienne.
  List<SleepEntry> get sleepEntries => List.unmodifiable(_sleep);

  SleepEntry? get lastNight => _sleep.isEmpty ? null : _sleep.first;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final rawCourses = _prefs!.getString(_coursesKey);
    final rawSleep = _prefs!.getString(_sleepKey);

    _courses = rawCourses == null
        ? sampleCourses()
        : (jsonDecode(rawCourses) as List)
            .map((e) => Course.fromJson(e as Map<String, dynamic>))
            .toList();
    _sleep = rawSleep == null
        ? sampleSleep(DateTime.now())
        : (jsonDecode(rawSleep) as List)
            .map((e) => SleepEntry.fromJson(e as Map<String, dynamic>))
            .toList();
    _sortSleep();
    notifyListeners();
  }

  List<Course> coursesOn(int weekday) =>
      _courses.where((c) => c.weekday == weekday).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  void addCourse(Course course) {
    _courses.add(course);
    _changed();
  }

  void removeCourse(String id) {
    _courses.removeWhere((c) => c.id == id);
    _changed();
  }

  /// Ajoute une nuit (remplace celle du même jour si elle existe).
  void addSleep(SleepEntry entry) {
    _sleep.removeWhere((e) => e.date == entry.date);
    _sleep.add(entry);
    _sortSleep();
    _changed();
  }

  void removeSleep(SleepEntry entry) {
    _sleep.remove(entry);
    _changed();
  }

  /// Les [count] dernières nuits, de la plus ancienne à la plus récente.
  List<SleepEntry> recentNights([int count = 7]) =>
      _sleep.take(count).toList().reversed.toList();

  double? averageSleepHours([int count = 7]) {
    final nights = _sleep.take(count).toList();
    if (nights.isEmpty) return null;
    return nights.map((e) => e.hours).reduce((a, b) => a + b) / nights.length;
  }

  /// Minutes manquantes par rapport à 8 h sur les [count] dernières nuits.
  int sleepDebtMinutes([int count = 7, int goal = 8 * 60]) => _sleep
      .take(count)
      .map((e) => (goal - e.durationMinutes).clamp(0, goal).toInt())
      .fold(0, (a, b) => a + b);

  Future<void> resetDemo() async {
    _courses = sampleCourses();
    _sleep = sampleSleep(DateTime.now());
    _sortSleep();
    _changed();
  }

  /// Supprime tous les cours et toutes les nuits. La liste vide est
  /// sauvegardée : les exemples ne reviennent pas au prochain lancement.
  void clearAll() {
    _courses = [];
    _sleep = [];
    _changed();
  }

  void _sortSleep() => _sleep.sort((a, b) => b.date.compareTo(a.date));

  void _changed() {
    notifyListeners();
    _prefs?.setString(
        _coursesKey, jsonEncode(_courses.map((c) => c.toJson()).toList()));
    _prefs?.setString(
        _sleepKey, jsonEncode(_sleep.map((e) => e.toJson()).toList()));
  }
}

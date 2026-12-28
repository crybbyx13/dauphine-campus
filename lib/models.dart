/// Modèles de données de l'appli.
///
/// Les heures sont stockées en minutes depuis minuit (ex. 8h30 = 510),
/// ce qui simplifie les calculs de créneaux libres.
library;

enum CourseType {
  cm('CM', 'Cours magistral'),
  td('TD', 'Travaux dirigés'),
  exam('Exam', 'Examen');

  const CourseType(this.short, this.label);
  final String short;
  final String label;
}

class Course {
  Course({
    required this.id,
    required this.title,
    required this.weekday,
    required this.start,
    required this.end,
    this.room = '',
    this.type = CourseType.cm,
  });

  final String id;
  final String title;

  /// 1 = lundi … 7 = dimanche (même convention que [DateTime.weekday]).
  final int weekday;
  final int start;
  final int end;
  final String room;
  final CourseType type;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'weekday': weekday,
        'start': start,
        'end': end,
        'room': room,
        'type': type.name,
      };

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        id: j['id'] as String,
        title: j['title'] as String,
        weekday: j['weekday'] as int,
        start: j['start'] as int,
        end: j['end'] as int,
        room: (j['room'] ?? '') as String,
        type: CourseType.values.byName(j['type'] as String),
      );
}

class SleepEntry {
  SleepEntry({
    required DateTime date,
    required this.bedtime,
    required this.wakeTime,
    this.quality = 3,
  }) : date = DateTime(date.year, date.month, date.day);

  /// Jour du réveil.
  final DateTime date;
  final int bedtime;
  final int wakeTime;

  /// Ressenti de 1 (épuisé) à 5 (en pleine forme).
  final int quality;

  int get durationMinutes {
    final d = wakeTime - bedtime;
    return d <= 0 ? d + 1440 : d;
  }

  double get hours => durationMinutes / 60;

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'bedtime': bedtime,
        'wakeTime': wakeTime,
        'quality': quality,
      };

  factory SleepEntry.fromJson(Map<String, dynamic> j) => SleepEntry(
        date: DateTime.parse(j['date'] as String),
        bedtime: j['bedtime'] as int,
        wakeTime: j['wakeTime'] as int,
        quality: (j['quality'] ?? 3) as int,
      );
}

const weekdayNames = [
  'Lundi',
  'Mardi',
  'Mercredi',
  'Jeudi',
  'Vendredi',
  'Samedi',
  'Dimanche',
];
const weekdayShort = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
const qualityEmojis = ['😫', '😕', '😐', '🙂', '😴'];

String formatTime(int minutes) {
  final m = minutes % 1440;
  return '${m ~/ 60}h${(m % 60).toString().padLeft(2, '0')}';
}

String formatDuration(int minutes) =>
    '${minutes ~/ 60}h${(minutes % 60).toString().padLeft(2, '0')}';

String formatDate(DateTime d) =>
    '${weekdayShort[d.weekday - 1]} ${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}';

import 'models.dart';

/// Emploi du temps d'exemple (type L2), chargé au premier lancement.
/// Tu peux supprimer ces cours (glisser vers la gauche) et ajouter les tiens.
List<Course> sampleCourses() {
  var n = 0;
  Course c(String title, int day, int start, int end, String room,
          CourseType type) =>
      Course(
        id: 'demo-${n++}',
        title: title,
        weekday: day,
        start: start,
        end: end,
        room: room,
        type: type,
      );
  int h(int hour, [int min = 0]) => hour * 60 + min;

  return [
    c('Microéconomie', 1, h(8, 30), h(10), 'Amphi 8', CourseType.cm),
    c('Statistiques', 1, h(10, 15), h(11, 45), 'Salle B 205', CourseType.td),
    c('Droit des affaires', 1, h(14), h(15, 30), 'Amphi 4', CourseType.cm),
    c('Macroéconomie', 2, h(9), h(12, 15), 'Amphi 2', CourseType.cm),
    c('Anglais', 2, h(13, 45), h(15, 15), 'Salle C 110', CourseType.td),
    c('Mathématiques', 3, h(8, 30), h(11, 45), 'Salle A 301', CourseType.td),
    c('Comptabilité', 4, h(10, 15), h(11, 45), 'Amphi 8', CourseType.cm),
    c('Python', 4, h(13, 45), h(17), 'Salle info P 12', CourseType.td),
    c('Statistiques', 5, h(8, 30), h(10), 'Amphi 4', CourseType.cm),
    c('Microéconomie', 5, h(10, 15), h(11, 45), 'Salle B 112', CourseType.td),
  ];
}

/// Quelques nuits d'exemple pour que le graphique ne soit pas vide.
List<SleepEntry> sampleSleep(DateTime today) {
  const nights = [
    // (jours avant aujourd'hui, coucher, réveil, ressenti)
    (6, 23 * 60 + 30, 7 * 60 + 15, 4),
    (5, 24 * 60 + 45, 7 * 60, 2),
    (4, 23 * 60, 7 * 60 + 30, 4),
    (3, 25 * 60 + 30, 8 * 60, 2),
    (2, 23 * 60 + 15, 7 * 60 + 45, 5),
    (1, 24 * 60, 9 * 60, 4),
  ];
  return [
    for (final (daysAgo, bed, wake, q) in nights)
      SleepEntry(
        date: today.subtract(Duration(days: daysAgo)),
        bedtime: bed % 1440,
        wakeTime: wake,
        quality: q,
      ),
  ];
}

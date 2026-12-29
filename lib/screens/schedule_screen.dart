import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';

enum _MenuAction { clear, reset }

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;
    return DefaultTabController(
      length: 6,
      initialIndex: today > 6 ? 0 : today - 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Emploi du temps'),
          actions: [
            PopupMenuButton<_MenuAction>(
              onSelected: (action) => _onMenu(context, action),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _MenuAction.clear,
                  child: Text('Tout effacer'),
                ),
                PopupMenuItem(
                  value: _MenuAction.reset,
                  child: Text("Recharger les données d'exemple"),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            tabs: [
              for (var d = 1; d <= 6; d++) Tab(text: weekdayShort[d - 1]),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: state,
          builder: (context, _) => TabBarView(
            children: [
              for (var d = 1; d <= 6; d++)
                _DayView(state: state, weekday: d, isToday: d == today),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton.extended(
            onPressed: () => _addCourse(context),
            icon: const Icon(Icons.add),
            label: const Text('Cours'),
          ),
        ),
      ),
    );
  }

  /// Les deux actions remplacent toutes les données : on demande d'abord.
  Future<void> _onMenu(BuildContext context, _MenuAction action) async {
    final clear = action == _MenuAction.clear;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(clear ? 'Tout effacer ?' : 'Recharger les exemples ?'),
        content: Text(clear
            ? 'Tous les cours et toutes les nuits seront supprimés de cet '
                'appareil. Tu ne pourras pas revenir en arrière.'
            : 'Tes cours et tes nuits seront remplacés par les données '
                "d'exemple. Tu ne pourras pas revenir en arrière."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(clear ? 'Effacer' : 'Recharger'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    clear ? state.clearAll() : state.resetDemo();
    if (!context.mounted) return;
    // Retire un éventuel « Annuler » qui ferait revenir un cours supprimé.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        // Bref : le message recouvre le bouton « + Cours ».
        duration: const Duration(seconds: 2),
        content: Text(
            clear ? 'Tout est effacé.' : "Données d'exemple rechargées."),
      ));
  }

  Future<void> _addCourse(BuildContext context) async {
    final weekday = DefaultTabController.of(context).index + 1;
    final course = await showModalBottomSheet<Course>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CourseForm(initialWeekday: weekday),
    );
    if (course != null) state.addCourse(course);
  }
}

class _DayView extends StatelessWidget {
  const _DayView({
    required this.state,
    required this.weekday,
    required this.isToday,
  });
  final AppState state;
  final int weekday;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final courses = state.coursesOn(weekday);
    final theme = Theme.of(context);
    if (courses.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.beach_access, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            const Text('Aucun cours ce jour-là'),
          ],
        ),
      );
    }
    final total = courses.fold(0, (sum, c) => sum + c.end - c.start);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text(
          '${isToday ? "Aujourd'hui · " : ''}${weekdayNames[weekday - 1]} — '
          '${courses.length} cours, ${formatDuration(total)}',
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < courses.length; i++) ...[
          if (i > 0 && courses[i].start - courses[i - 1].end >= 30)
            _GapTile(minutes: courses[i].start - courses[i - 1].end),
          _CourseCard(
            course: courses[i],
            onDelete: () {
              final removed = courses[i];
              state.removeCourse(removed.id);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text('« ${removed.title} » supprimé'),
                  action: SnackBarAction(
                    label: 'Annuler',
                    onPressed: () => state.addCourse(removed),
                  ),
                ));
            },
          ),
        ],
      ],
    );
  }
}

class _GapTile extends StatelessWidget {
  const _GapTile({required this.minutes});
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Row(
        children: [
          Icon(Icons.coffee_outlined, size: 16, color: color),
          const SizedBox(width: 8),
          Text('Pause ${formatDuration(minutes)}',
              style: TextStyle(color: color)),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.onDelete});
  final Course course;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = switch (course.type) {
      CourseType.cm => scheme.primary,
      CourseType.td => scheme.tertiary,
      CourseType.exam => scheme.error,
    };
    return Dismissible(
      key: ValueKey(course.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(course.title,
                                style: theme.textTheme.titleMedium),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(course.type.short,
                                style: TextStyle(
                                    color: color, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                          '${formatTime(course.start)} – ${formatTime(course.end)}'),
                      if (course.room.isNotEmpty)
                        Row(
                          children: [
                            Icon(Icons.place_outlined,
                                size: 16, color: scheme.outline),
                            const SizedBox(width: 4),
                            Text(course.room,
                                style: TextStyle(color: scheme.outline)),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formulaire d'ajout d'un cours, affiché dans une feuille modale.
class CourseForm extends StatefulWidget {
  const CourseForm({super.key, required this.initialWeekday});
  final int initialWeekday;

  @override
  State<CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends State<CourseForm> {
  final _title = TextEditingController();
  final _room = TextEditingController();
  late int _weekday = widget.initialWeekday;
  CourseType _type = CourseType.cm;
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 30);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 0);
  String? _error;

  int _min(TimeOfDay t) => t.hour * 60 + t.minute;

  @override
  void dispose() {
    _title.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _pick(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  void _save() {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Donne un nom au cours.');
      return;
    }
    if (_min(_end) <= _min(_start)) {
      setState(() => _error = 'La fin doit être après le début.');
      return;
    }
    Navigator.pop(
      context,
      Course(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _title.text.trim(),
        weekday: _weekday,
        start: _min(_start),
        end: _min(_end),
        room: _room.text.trim(),
        type: _type,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Nouveau cours',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Matière',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _room,
              decoration: const InputDecoration(
                labelText: 'Salle (facultatif)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<CourseType>(
              segments: [
                for (final t in CourseType.values)
                  ButtonSegment(value: t, label: Text(t.short)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: [
                for (var d = 1; d <= 6; d++)
                  ChoiceChip(
                    label: Text(weekdayShort[d - 1]),
                    selected: _weekday == d,
                    onSelected: (_) => setState(() => _weekday = d),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text('Début ${formatTime(_min(_start))}'),
                    onPressed: () => _pick(true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text('Fin ${formatTime(_min(_end))}'),
                    onPressed: () => _pick(false),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Ajouter')),
          ],
        ),
      ),
    );
  }
}

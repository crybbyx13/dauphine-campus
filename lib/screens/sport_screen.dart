import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/planner.dart';
import '../models.dart';

class SportScreen extends StatelessWidget {
  const SportScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créneaux sport')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final today = DateTime.now().weekday;
          final last = state.lastNight;
          final tired = last != null && last.hours < 6.5;
          final suggestions = suggestWeek(
            state.courses,
            lastSleepHours: last?.hours,
            today: today,
          );
          final totalMinutes =
              suggestions.fold(0, (sum, s) => sum + s.end - s.start);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InfoCard(
                icon: tired ? Icons.battery_2_bar : Icons.favorite_outline,
                text: tired
                    ? 'Ta dernière nuit a été courte '
                        '(${formatDuration(last.durationMinutes)}). '
                        "Aujourd'hui on reste sur une séance douce."
                    : "L'OMS recommande au moins 150 min d'activité "
                        'modérée par semaine. Ces créneaux en totalisent '
                        '${formatDuration(totalMinutes)}.',
              ),
              const SizedBox(height: 16),
              Text('Calculés à partir de ton emploi du temps',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (suggestions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aucun créneau libre assez long cette semaine.'),
                ),
              for (final s in suggestions)
                _SuggestionCard(suggestion: s, isToday: s.weekday == today),
              const SizedBox(height: 8),
              Text(
                'Dimanche : repos 😌',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                  style: TextStyle(color: scheme.onSecondaryContainer)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion, required this.isToday});
  final SportSuggestion suggestion;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = suggestion;
    return Card(
      shape: isToday
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.primary, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(s.activity.icon,
                  color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${weekdayNames[s.weekday - 1]} · '
                          '${formatTime(s.start)} – ${formatTime(s.end)}',
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      if (isToday)
                        Text("Aujourd'hui",
                            style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(s.activity.name, style: theme.textTheme.titleMedium),
                  Text(s.activity.where),
                  const SizedBox(height: 4),
                  Text(s.reason,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

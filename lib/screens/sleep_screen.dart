import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/planner.dart';
import '../models.dart';

class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sommeil')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addNight(context),
        icon: const Icon(Icons.add),
        label: const Text('Ma nuit'),
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final theme = Theme.of(context);
          final tomorrow = DateTime.now().add(const Duration(days: 1)).weekday;
          final advice = bedtimeFor(state.courses, tomorrow);
          final avg = state.averageSleepHours();
          final last = state.lastNight;
          final entries = state.sleepEntries;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ce soir, couche-toi vers',
                          style: TextStyle(
                              color: theme.colorScheme.onPrimaryContainer)),
                      Text(formatTime(advice.bedtime),
                          style: theme.textTheme.displaySmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        'Réveil à ${formatTime(advice.wakeTime)} pour 8 h de '
                        'sommeil. ${advice.reason}',
                        style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Stat(
                    label: 'Moyenne',
                    value: avg == null
                        ? '–'
                        : formatDuration((avg * 60).round()),
                  ),
                  _Stat(
                    label: 'Dernière nuit',
                    value: last == null
                        ? '–'
                        : formatDuration(last.durationMinutes),
                  ),
                  _Stat(
                    label: 'Dette / 8 h',
                    value: formatDuration(state.sleepDebtMinutes()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (entries.isNotEmpty) _SleepChart(nights: state.recentNights()),
              const SizedBox(height: 16),
              Text('Historique', style: theme.textTheme.titleMedium),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aucune nuit enregistrée pour le moment.'),
                ),
              for (final e in entries)
                Dismissible(
                  key: ValueKey('sleep-${e.date.toIso8601String()}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => state.removeSleep(e),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: theme.colorScheme.errorContainer,
                    child: const Icon(Icons.delete_outline),
                  ),
                  child: ListTile(
                    leading: Text(qualityEmojis[e.quality - 1],
                        style: const TextStyle(fontSize: 26)),
                    title: Text(formatDate(e.date)),
                    subtitle: Text(
                        '${formatTime(e.bedtime)} → ${formatTime(e.wakeTime)}'),
                    trailing: Text(formatDuration(e.durationMinutes),
                        style: theme.textTheme.titleMedium),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addNight(BuildContext context) async {
    final entry = await showModalBottomSheet<SleepEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SleepForm(),
    );
    if (entry != null) state.addSleep(entry);
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Text(value, style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _SleepChart extends StatelessWidget {
  const _SleepChart({required this.nights});

  /// De la plus ancienne à la plus récente.
  final List<SleepEntry> nights;

  static const _maxHours = 10.0;
  static const _barArea = 140.0;
  static const _top = 22.0; // libellé de valeur au-dessus de la barre
  static const _bottom = 24.0; // libellé du jour sous la barre

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Color colorFor(double h) => h >= 7
        ? scheme.primary
        : h >= 6
            ? scheme.tertiary
            : scheme.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${nights.length} dernières nuits',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            SizedBox(
              height: _top + _barArea + _bottom,
              child: Stack(
                children: [
                  // Ligne d'objectif à 8 h
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: _bottom + _barArea * 8 / _maxHours,
                    child: Row(
                      children: [
                        Expanded(
                            child: Container(height: 1, color: scheme.outline)),
                        const SizedBox(width: 4),
                        Text('8 h',
                            style: theme.textTheme.labelSmall
                                ?.copyWith(color: scheme.outline)),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    right: 28,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final n in nights)
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                SizedBox(
                                  height: _top,
                                  child: Text(n.hours.toStringAsFixed(1),
                                      style: theme.textTheme.labelSmall),
                                ),
                                Container(
                                  height: _barArea *
                                      min(n.hours, _maxHours) /
                                      _maxHours,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: colorFor(n.hours),
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6)),
                                  ),
                                ),
                                SizedBox(
                                  height: _bottom,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                        weekdayShort[n.date.weekday - 1],
                                        style: theme.textTheme.labelSmall),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Formulaire pour enregistrer une nuit.
class SleepForm extends StatefulWidget {
  const SleepForm({super.key});

  @override
  State<SleepForm> createState() => _SleepFormState();
}

class _SleepFormState extends State<SleepForm> {
  DateTime _date = DateTime.now();
  TimeOfDay _bed = const TimeOfDay(hour: 23, minute: 30);
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 30);
  int _quality = 4;

  SleepEntry get _entry => SleepEntry(
        date: _date,
        bedtime: _bed.hour * 60 + _bed.minute,
        wakeTime: _wake.hour * 60 + _wake.minute,
        quality: _quality,
      );

  Future<void> _pickTime(bool isBed) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isBed ? _bed : _wake,
    );
    if (picked == null) return;
    setState(() {
      if (isBed) {
        _bed = picked;
      } else {
        _wake = picked;
      }
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Ma nuit', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text('Réveil le ${formatDate(_date)}'),
            onPressed: _pickDate,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.bedtime_outlined),
                  label: Text('Coucher ${formatTime(_entry.bedtime)}'),
                  onPressed: () => _pickTime(true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.wb_sunny_outlined),
                  label: Text('Réveil ${formatTime(_entry.wakeTime)}'),
                  onPressed: () => _pickTime(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Durée : ${formatDuration(_entry.durationMinutes)}',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text('Comment tu te sens ?', style: theme.textTheme.titleSmall),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var q = 1; q <= 5; q++)
                ChoiceChip(
                  label: Text(qualityEmojis[q - 1],
                      style: const TextStyle(fontSize: 22)),
                  selected: _quality == q,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _quality = q),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context, _entry),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}

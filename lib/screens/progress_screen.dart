import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/profile_service.dart';
import '../services/progress_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/progress_math.dart';

const _red = Color(0xFFB4423A);

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.profile, required this.version});

  final UserProfile? profile;
  final int version;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late Future<ProgressData> _future = _load();

  Future<ProgressData> _load() =>
      ProgressService.load(widget.profile?.targetExams ?? const []);

  @override
  void didUpdateWidget(ProgressScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version || oldWidget.profile != widget.profile) {
      _refresh();
    }
  }

  void _refresh() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return FutureBuilder<ProgressData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: OutlinedButton(onPressed: _refresh, child: Text(lang.t('retry'))),
            ),
          );
        }
        final data = snapshot.data!;
        final hours = lang.t('hours_short');
        final mins = lang.t('minutes_short');
        final average = data.averageScore;

        return RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(lang.t('nav_progress'), style: AppTheme.heading(24)),
              const SizedBox(height: 16),
              _OverallCard(value: data.overall),
              const SizedBox(height: 12),
              Row(
                children: [
                  _StatCard(
                    value: formatStudyTime(data.totalMinutes, hours, mins),
                    label: lang.t('study_hours'),
                  ),
                  const SizedBox(width: 10),
                  _StatCard(value: '${data.lessonsDone}', label: lang.t('lessons_done')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _StatCard(value: '${data.testsTaken}', label: lang.t('tests_taken')),
                  const SizedBox(width: 10),
                  _StatCard(
                    value: average == null ? '–' : '${(average * 100).round()}%',
                    label: lang.t('avg_score'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _WeekCard(week: data.week, weekdays: data.weekdays),
              const SizedBox(height: 16),
              _SubjectCard(scores: data.subjectScores),
              const SizedBox(height: 16),
              _CalendarCard(studiedDays: data.studiedDays, streak: data.streak),
            ],
          ),
        );
      },
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: value,
                  strokeWidth: 10,
                  backgroundColor: AppColors.navyLight,
                  color: AppColors.amber,
                ),
                Center(
                  child: Text(
                    '${(value * 100).round()}%',
                    style: AppTheme.heading(24, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.t('progress_overall'),
                  style: AppTheme.heading(17, color: Colors.white, weight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  lang.t('progress_overall_hint'),
                  style: const TextStyle(fontSize: 13, color: AppColors.onNavyMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: AppTheme.heading(20)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.week, required this.weekdays});

  final List<int> week;
  final List<int> weekdays;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final total = week.fold(0, (sum, m) => sum + m);
    final highest = math.max(1, week.fold(0, (a, b) => math.max(a, b)));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lang.t('weekly_activity'), style: AppTheme.heading(16, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              '${formatStudyTime(total, lang.t('hours_short'), lang.t('minutes_short'))} ${lang.t('this_week')}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < week.length; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            week[i] > 0 ? '${week[i]}' : '',
                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 22,
                            height: math.max(4, 96 * week[i] / highest).toDouble(),
                            decoration: BoxDecoration(
                              color: i == week.length - 1 ? AppColors.navy : AppColors.teal,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lang.t('wd_${weekdays[i]}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.scores});

  final Map<String, double> scores;

  Color _colorFor(double value) {
    if (value >= 0.7) return AppColors.teal;
    if (value >= 0.5) return AppColors.amber;
    return _red;
  }

  Widget _chips(List<String> names, Color background, Color text) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final name in names)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(name, style: TextStyle(fontSize: 13, color: text)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final entries = scores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final strong = [for (final e in entries) if (e.value >= 0.7) lang.t('subject_${e.key}')];
    final weak = [for (final e in entries) if (e.value < 0.5) lang.t('subject_${e.key}')];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('subject_performance'),
              style: AppTheme.heading(16, weight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              Text(
                lang.t('no_tests_yet'),
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            for (final entry in entries) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      lang.t('subject_${entry.key}'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Text(
                    '${(entry.value * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: entry.value,
                minHeight: 7,
                borderRadius: BorderRadius.circular(4),
                backgroundColor: const Color(0xFFEEF0F4),
                color: _colorFor(entry.value),
              ),
              const SizedBox(height: 14),
            ],
            if (strong.isNotEmpty) ...[
              Text(
                lang.t('strengths'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.tealDark,
                ),
              ),
              const SizedBox(height: 8),
              _chips(strong, AppColors.tealSoft, const Color(0xFF173F3B)),
              const SizedBox(height: 12),
            ],
            if (weak.isNotEmpty) ...[
              Text(
                lang.t('weak_areas'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.amberText,
                ),
              ),
              const SizedBox(height: 8),
              _chips(weak, AppColors.amberSoft, const Color(0xFF6B4500)),
            ],
          ],
        ),
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.studiedDays, required this.streak});

  final Set<String> studiedDays;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final today = DateTime.now();
    final firstWeekday = DateTime(today.year, today.month, 1).weekday;
    final totalDays = daysInMonth(today.year, today.month);

    final cells = <Widget>[
      for (var w = 1; w <= 7; w++)
        Center(
          child: Text(
            lang.t('wdn_$w'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
      for (var i = 1; i < firstWeekday; i++) const SizedBox.shrink(),
      for (var day = 1; day <= totalDays; day++)
        _DayCell(
          day: day,
          studied: studiedDays.contains(dayKey(DateTime(today.year, today.month, day))),
          isToday: day == today.day,
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${lang.t('streak_calendar')} · ${lang.t('m_${today.month}')} ${today.year}',
                    style: AppTheme.heading(16, weight: FontWeight.w700),
                  ),
                ),
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 18,
                  color: Color(0xFFC98A1B),
                ),
                const SizedBox(width: 4),
                Text(
                  '$streak',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.amberText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.1,
              children: cells,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  lang.t('studied'),
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.studied, required this.isToday});

  final int day;
  final bool studied;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: studied ? AppColors.teal : const Color(0xFFEEF0F4),
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: AppColors.amber, width: 2) : null,
      ),
      child: Text(
        '$day',
        style: TextStyle(
          fontSize: 11,
          fontWeight: studied ? FontWeight.w700 : FontWeight.w500,
          color: studied ? Colors.white : AppColors.textMuted,
        ),
      ),
    );
  }
}

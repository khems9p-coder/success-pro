import 'package:successpro/guide/exam_guide_screen.dart';
import 'package:successpro/screens/current_affairs_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/course.dart';
import '../models/exam.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/greeting.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.stats,
    required this.onOpenTab,
    required this.onOpenCourse,
  });

  final UserProfile? profile;
  final StudyStats stats;
  final ValueChanged<int> onOpenTab;
  final ValueChanged<Course> onOpenCourse;

  void _comingSoon(BuildContext context) {
    final lang = LanguageScope.read(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(lang.t('coming_soon_tab'))));
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final firstName = profile?.firstName ?? '';
    final greeting =
        '${lang.t(greetingKey(DateTime.now().hour))}, ${firstName.isEmpty ? lang.t('aspirant') : firstName}!';
    final exams = [
      for (final id in profile?.targetExams ?? const <String>[]) examById(id),
    ].whereType<Exam>().toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.navy,
              child: Text(
                profile?.initials ?? '',
                style: AppTheme.heading(15, color: AppColors.amber),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting, style: AppTheme.heading(19)),
                  if (exams.isNotEmpty)
                    Text(
                      '${lang.t('target')}: ${exams.map((e) => e.name).join(', ')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _comingSoon(context),
              icon: const Icon(Icons.notifications_none_rounded, color: AppColors.navy),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _GoalCard(stats: stats),
        const SizedBox(height: 18),
        _ContinueCard(
          stats: stats,
          onBrowse: () => onOpenTab(1),
          onResume: onOpenCourse,
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _QuickAction(
              icon: Icons.menu_book_outlined,
              label: lang.t('nav_courses'),
              color: AppColors.navy,
              onTap: () => onOpenTab(1),
            ),
            _QuickAction(
              icon: Icons.fact_check_outlined,
              label: lang.t('mock_tests'),
              color: AppColors.tealDark,
              onTap: () => onOpenTab(2),
            ),
            _QuickAction(
              icon: Icons.newspaper_outlined,
              label: lang.t('current_affairs'),
              color: AppColors.amberText,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CurrentAffairsScreen())),
            ),
            _QuickAction(
              icon: Icons.description_outlined,
              label: lang.t('study_notes'),
              color: AppColors.navy,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ExamGuideScreen())),
            ),
          ],
        ),
        if (exams.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text(
            lang.t('exam_updates'),
            style: AppTheme.heading(17, weight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < exams.length; i++)
                  _ExamUpdateRow(exam: exams[i], showDivider: i < exams.length - 1),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.stats});

  final StudyStats stats;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final minutes = stats.todayMinutes;
    final value = (minutes / dailyGoalMinutes).clamp(0, 1).toDouble();
    final String message;
    if (minutes == 0) {
      message = lang.t('goal_start');
    } else if (minutes >= dailyGoalMinutes) {
      message = lang.t('goal_done');
    } else {
      message = lang.t('goal_keep');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              height: 84,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 9,
                    backgroundColor: AppColors.tealSoft,
                    color: AppColors.teal,
                  ),
                  Center(
                    child: Text('${(value * 100).round()}%', style: AppTheme.heading(20)),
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
                    lang.t('todays_goal'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$minutes / $dailyGoalMinutes ${lang.t('minutes_short')}',
                    style: AppTheme.heading(17, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: const TextStyle(fontSize: 13, color: AppColors.text),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: Color(0xFFC98A1B),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${stats.streak} ${lang.t('streak_days')}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.amberText,
                        ),
                      ),
                    ],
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

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.stats,
    required this.onBrowse,
    required this.onResume,
  });

  final StudyStats stats;
  final VoidCallback onBrowse;
  final ValueChanged<Course> onResume;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final course = stats.lastCourse;
    final percent = course == null
        ? 0.0
        : (stats.lastProgress?.percentOf(course.lessonCount) ?? 0.0);
    final doneCount = stats.lastProgress?.completed.length ?? 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.t('continue_learning'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.onNavyMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            course == null ? lang.t('no_course_yet') : course.title(lang.language),
            style: AppTheme.heading(18, color: Colors.white, weight: FontWeight.w700),
          ),
          if (course != null) ...[
            const SizedBox(height: 6),
            Text(
              '$doneCount / ${course.lessonCount} ${lang.t('lessons')}',
              style: const TextStyle(fontSize: 13, color: AppColors.onNavyMuted),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    backgroundColor: AppColors.navyLight,
                    color: AppColors.amber,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(percent * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          FilledButton(
            onPressed: course == null ? onBrowse : () => onResume(course),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.navy,
              minimumSize: const Size(0, 44),
            ),
            child: Text(course == null ? lang.t('browse_courses') : lang.t('resume')),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamUpdateRow extends StatelessWidget {
  const _ExamUpdateRow({required this.exam, required this.showDivider});

  final Exam exam;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: Color(0xFFEEF0F4)))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              exam.short,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.amber,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lang.t('date_tba'),
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

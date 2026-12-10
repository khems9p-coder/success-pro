import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/course.dart';
import '../models/exam.dart';
import '../services/course_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'lesson_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({super.key, required this.course});

  final Course course;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late Future<List<Lesson>> _lessons = CourseService.loadLessons(widget.course.id);
  CourseProgress? _progress;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final all = await CourseService.loadProgress();
      if (!mounted) return;
      setState(() => _progress = all[widget.course.id]);
    } catch (_) {
      // Progress is optional; the lessons still show.
    }
  }

  int _nextIndex(List<Lesson> lessons) {
    final done = _progress?.completed ?? const <String>{};
    for (var i = 0; i < lessons.length; i++) {
      if (!done.contains(lessons[i].id)) return i;
    }
    return 0;
  }

  Future<void> _openLesson(List<Lesson> lessons, int index) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(
          course: widget.course,
          lessons: lessons,
          index: index,
          completed: {...?_progress?.completed},
        ),
      ),
    );
    await _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final course = widget.course;
    final done = _progress?.completed ?? const <String>{};

    return FutureBuilder<List<Lesson>>(
      future: _lessons,
      builder: (context, snapshot) {
        final lessons = snapshot.data ?? const <Lesson>[];
        final Widget lessonList;
        if (snapshot.connectionState != ConnectionState.done) {
          lessonList = const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          lessonList = Padding(
            padding: const EdgeInsets.all(20),
            child: OutlinedButton(
              onPressed: () => setState(() {
                _lessons = CourseService.loadLessons(course.id);
              }),
              child: Text(lang.t('retry')),
            ),
          );
        } else {
          final rows = <Widget>[];
          String? currentModule;
          for (var i = 0; i < lessons.length; i++) {
            final lesson = lessons[i];
            final module = lesson.module(lang.language);
            if (module != currentModule) {
              currentModule = module;
              rows.add(Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                child: Text(
                  module,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ));
            }
            final isDone = done.contains(lesson.id);
            rows.add(InkWell(
              onTap: () => _openLesson(lessons, i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: isDone ? AppColors.teal : const Color(0xFFEEF0F4),
                      child: isDone
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson.title(lang.language),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${lesson.minutes} ${lang.t('minutes_short')}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            ));
          }
          lessonList = Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [...rows, const SizedBox(height: 6)],
            ),
          );
        }

        final percent = _progress?.percentOf(course.lessonCount) ?? 0;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.navy,
            surfaceTintColor: AppColors.navy,
            foregroundColor: Colors.white,
          ),
          body: ListView(
            children: [
              Container(
                color: AppColors.navy,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final id in course.exams.take(4))
                          if (examById(id) != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.amber,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                examById(id)!.short,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      course.title(lang.language),
                      style: AppTheme.heading(22, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      course.description(lang.language),
                      style: const TextStyle(fontSize: 14, color: AppColors.onNavyMuted),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${course.lessonCount} ${lang.t('lessons')} · ${course.totalMinutes} ${lang.t('minutes_short')}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                        ),
                        const Spacer(),
                        Text(
                          '${done.length} / ${course.lessonCount}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.tealDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percent,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: AppColors.border,
                      color: AppColors.teal,
                    ),
                    const SizedBox(height: 18),
                    lessonList,
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: lessons.isEmpty
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    decoration: const BoxDecoration(
                      color: AppColors.card,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: FilledButton(
                      onPressed: () => _openLesson(lessons, _nextIndex(lessons)),
                      child: Text(
                        done.isEmpty ? lang.t('start_course') : lang.t('continue_course'),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

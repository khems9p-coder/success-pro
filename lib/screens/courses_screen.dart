import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/course.dart';
import '../models/exam.dart';
import '../services/course_service.dart';
import '../services/profile_service.dart';
import '../services/seed_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/subject_thumb.dart';
import 'course_detail_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({
    super.key,
    required this.profile,
    required this.version,
    required this.onStudyChanged,
  });

  final UserProfile? profile;

  /// Goes up whenever study progress changes, so the list refreshes.
  final int version;
  final Future<void> Function() onStudyChanged;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesData {
  const _CoursesData(this.courses, this.progress);
  final List<Course> courses;
  final Map<String, CourseProgress> progress;
}

class _CoursesScreenState extends State<CoursesScreen> {
  late Future<_CoursesData> _future = _load();
  bool _onlyMine = true;
  bool _uploading = false;

  @override
  void didUpdateWidget(CoursesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) _refresh();
  }

  Future<_CoursesData> _load() async {
    final courses = await CourseService.loadCourses();
    final progress = await CourseService.loadProgress();
    return _CoursesData(courses, progress);
  }

  void _refresh() => setState(() => _future = _load());

  Future<void> _open(Course course) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CourseDetailScreen(course: course)),
    );
    await widget.onStudyChanged();
  }

  Future<void> _uploadSamples() async {
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _uploading = true);
    try {
      await SeedService.uploadSamples();
      messenger.showSnackBar(SnackBar(content: Text(lang.t('uploaded'))));
      if (mounted) _refresh();
    } on FirebaseException catch (error) {
      final key = error.code == 'permission-denied' ? 'err_permission' : 'err_generic';
      messenger.showSnackBar(SnackBar(content: Text(lang.t(key))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(lang.t('err_generic'))));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget _message(String text, String action, VoidCallback? onTap) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onTap, child: Text(action)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final myExams = widget.profile?.targetExams ?? const <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Text(lang.t('nav_courses'), style: AppTheme.heading(24)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(lang.t('my_exams_filter')),
                selected: _onlyMine,
                onSelected: (_) => setState(() => _onlyMine = true),
              ),
              ChoiceChip(
                label: Text(lang.t('all_filter')),
                selected: !_onlyMine,
                onSelected: (_) => setState(() => _onlyMine = false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FutureBuilder<_CoursesData>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _message(lang.t('err_generic'), lang.t('retry'), _refresh);
              }
              final data = snapshot.data!;
              if (data.courses.isEmpty) {
                return _message(
                  lang.t('no_courses'),
                  lang.t('upload_samples'),
                  _uploading ? null : _uploadSamples,
                );
              }
              final shown = _onlyMine && myExams.isNotEmpty
                  ? data.courses.where((c) => c.exams.any(myExams.contains)).toList()
                  : data.courses;
              return RefreshIndicator(
                onRefresh: () async => _refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    if (shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Text(
                          lang.t('not_for_exams'),
                          style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
                        ),
                      ),
                    for (final course in shown)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CourseCard(
                          course: course,
                          progress: data.progress[course.id],
                          onTap: () => _open(course),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.progress, required this.onTap});

  final Course course;
  final CourseProgress? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final percent = progress?.percentOf(course.lessonCount) ?? 0;
    final tags = [
      for (final id in course.exams.take(3)) examById(id)?.short,
    ].whereType<String>().toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SubjectThumb(subject: course.subject),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tags.join(' · '),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.amberText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          course.title(lang.language),
                          style: AppTheme.heading(15, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${course.lessonCount} ${lang.t('lessons')} · ${course.totalMinutes} ${lang.t('minutes_short')}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                      backgroundColor: const Color(0xFFEEF0F4),
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${(percent * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

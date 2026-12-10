import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/language_controller.dart';
import '../models/course.dart';
import '../models/quiz.dart';
import '../models/update.dart';
import '../services/course_service.dart';
import '../services/quiz_service.dart';
import '../services/updates_service.dart';
import '../theme/app_colors.dart';
import 'course_detail_screen.dart';
import 'quiz_screen.dart';
import 'update_detail_screen.dart';

class _LessonHit {
  const _LessonHit(this.course, this.lesson);
  final Course course;
  final Lesson lesson;
}

class _SearchIndex {
  const _SearchIndex(this.courses, this.lessons, this.quizzes, this.updates);
  final List<Course> courses;
  final List<_LessonHit> lessons;
  final List<Quiz> quizzes;
  final List<Update> updates;
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  late final Future<_SearchIndex> _index = _buildIndex();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<_SearchIndex> _buildIndex() async {
    final courses = await CourseService.loadCourses();
    final lessons = <_LessonHit>[];
    for (final course in courses) {
      for (final lesson in await CourseService.loadLessons(course.id)) {
        lessons.add(_LessonHit(course, lesson));
      }
    }
    final quizzes = await QuizService.loadQuizzes();
    final updates = await UpdatesService.loadAll();
    return _SearchIndex(courses, lessons, quizzes, updates);
  }

  bool _has(String text) => text.toLowerCase().contains(_query.toLowerCase());

  bool _either(String Function(AppLanguage) title) =>
      _has(title(AppLanguage.english)) || _has(title(AppLanguage.assamese));

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Widget _section(String title, List<Widget> rows) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Card(clipBehavior: Clip.antiAlias, child: Column(children: rows)),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.navy),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: subtitle.isEmpty ? null : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final l = lang.language;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.card,
        surfaceTintColor: AppColors.card,
        foregroundColor: AppColors.navy,
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: lang.t('search_hint'),
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value.trim()),
        ),
      ),
      body: FutureBuilder<_SearchIndex>(
        future: _index,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final index = snapshot.data;
          if (snapshot.hasError || index == null) {
            return Center(child: Text(lang.t('err_generic')));
          }
          if (_query.length < 2) {
            return Center(
              child: Text(
                lang.t('search_start'),
                style: const TextStyle(color: AppColors.textMuted),
              ),
            );
          }

          final courses = index.courses.where((c) => _either(c.title)).toList();
          final lessons = index.lessons.where((h) => _either(h.lesson.title)).toList();
          final quizzes = index.quizzes.where((q) => _either(q.title)).toList();
          final updates = index.updates.where((u) => u.matches(_query)).toList();

          if (courses.isEmpty && lessons.isEmpty && quizzes.isEmpty && updates.isEmpty) {
            return Center(
              child: Text(
                lang.t('no_results'),
                style: const TextStyle(color: AppColors.textMuted),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (courses.isNotEmpty)
                _section(lang.t('nav_courses'), [
                  for (final c in courses)
                    _row(Icons.menu_book_outlined, c.title(l), c.description(l),
                        () => _open(CourseDetailScreen(course: c))),
                ]),
              if (lessons.isNotEmpty)
                _section(lang.t('section_lessons'), [
                  for (final h in lessons)
                    _row(Icons.article_outlined, h.lesson.title(l), h.course.title(l),
                        () => _open(CourseDetailScreen(course: h.course))),
                ]),
              if (quizzes.isNotEmpty)
                _section(lang.t('section_tests'), [
                  for (final q in quizzes)
                    _row(Icons.fact_check_outlined, q.title(l),
                        '${q.questionCount} ${lang.t('questions')}',
                        () => _open(QuizScreen(quiz: q))),
                ]),
              if (updates.isNotEmpty)
                _section(lang.t('current_affairs'), [
                  for (final u in updates)
                    _row(Icons.newspaper_outlined, u.title(l), u.summary(l),
                        () => _open(UpdateDetailScreen(update: u))),
                ]),
            ],
          );
        },
      ),
    );
  }
}

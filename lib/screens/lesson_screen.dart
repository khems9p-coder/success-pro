import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/course.dart';
import '../services/course_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/lesson_body.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.course,
    required this.lessons,
    required this.index,
    required this.completed,
  });

  final Course course;
  final List<Lesson> lessons;
  final int index;
  final Set<String> completed;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late int _index = widget.index;
  late final Set<String> _done = {...widget.completed};
  final _scroll = ScrollController();
  bool _busy = false;

  Lesson get _lesson => widget.lessons[_index];

  @override
  void initState() {
    super.initState();
    _markOpened();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _markOpened() async {
    try {
      await CourseService.openLesson(widget.course.id, _lesson.id);
    } catch (_) {
      // Not critical: the lesson still shows.
    }
  }

  void _goTo(int index) {
    setState(() => _index = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _markOpened();
  }

  Future<void> _completeAndNext() async {
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      if (!_done.contains(_lesson.id)) {
        await CourseService.completeLesson(widget.course.id, _lesson);
        _done.add(_lesson.id);
      }
      if (!mounted) return;
      if (_index < widget.lessons.length - 1) {
        _goTo(_index + 1);
      } else {
        messenger.showSnackBar(SnackBar(content: Text(lang.t('course_finished'))));
        navigator.pop();
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(lang.t('err_generic'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final lesson = _lesson;
    final isDone = _done.contains(lesson.id);
    final isLast = _index == widget.lessons.length - 1;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        foregroundColor: AppColors.navy,
        title: Text(
          '${lang.t('lesson_word')} ${_index + 1} / ${widget.lessons.length}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            lesson.module(lang.language),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.tealDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(lesson.title(lang.language), style: AppTheme.heading(22)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                '${lesson.minutes} ${lang.t('minutes_short')}',
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              if (isDone) ...[
                const SizedBox(width: 14),
                const Icon(Icons.check_circle, size: 16, color: AppColors.teal),
                const SizedBox(width: 4),
                Text(
                  lang.t('completed'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tealDark,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: LessonBody(text: lesson.body(lang.language)),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              if (_index > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : () => _goTo(_index - 1),
                    child: Text(lang.t('previous')),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _busy ? null : _completeAndNext,
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : Text(isLast ? lang.t('mark_done') : lang.t('done_next')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

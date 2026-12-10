import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/quiz.dart';
import '../services/profile_service.dart';
import '../services/quiz_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';
import '../widgets/subject_thumb.dart';
import 'quiz_screen.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.profile,
    required this.version,
    required this.onChanged,
  });

  final UserProfile? profile;
  final int version;
  final Future<void> Function() onChanged;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeData {
  const _PracticeData(this.quizzes, this.attempts);
  final List<Quiz> quizzes;
  final List<QuizAttempt> attempts;
}

class _PracticeScreenState extends State<PracticeScreen> {
  late Future<_PracticeData> _future = _load();
  bool _onlyMine = true;
  bool _uploading = false;

  @override
  void didUpdateWidget(PracticeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) _refresh();
  }

  Future<_PracticeData> _load() async {
    final quizzes = await QuizService.loadQuizzes();
    final attempts = await QuizService.loadAttempts();
    return _PracticeData(quizzes, attempts);
  }

  void _refresh() => setState(() => _future = _load());

  Future<void> _start(Quiz quiz) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => QuizScreen(quiz: quiz)),
    );
    await widget.onChanged();
  }

  Future<void> _uploadSamples() async {
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _uploading = true);
    try {
      await QuizService.uploadSamples();
      messenger.showSnackBar(SnackBar(content: Text(lang.t('uploaded_quizzes'))));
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
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text(lang.t('nav_practice'), style: AppTheme.heading(24)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            lang.t('practice_subtitle'),
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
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
          child: FutureBuilder<_PracticeData>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _message(lang.t('err_generic'), lang.t('retry'), _refresh);
              }
              final data = snapshot.data!;
              if (data.quizzes.isEmpty) {
                return _message(
                  lang.t('no_quizzes'),
                  lang.t('upload_quizzes'),
                  _uploading ? null : _uploadSamples,
                );
              }
              final shown = _onlyMine && myExams.isNotEmpty
                  ? data.quizzes.where((q) => q.exams.any(myExams.contains)).toList()
                  : data.quizzes;
              final best = <String, double>{};
              for (final attempt in data.attempts) {
                final current = best[attempt.quizId] ?? -1;
                if (attempt.percent > current) best[attempt.quizId] = attempt.percent;
              }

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
                    for (final quiz in shown)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _QuizCard(
                          quiz: quiz,
                          best: best[quiz.id],
                          onStart: () => _start(quiz),
                        ),
                      ),
                    if (data.attempts.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        lang.t('recent_results'),
                        style: AppTheme.heading(17, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        child: Column(
                          children: [
                            for (final attempt in data.attempts.take(5))
                              _AttemptRow(attempt: attempt),
                          ],
                        ),
                      ),
                    ],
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

class _QuizCard extends StatelessWidget {
  const _QuizCard({required this.quiz, required this.best, required this.onStart});

  final Quiz quiz;
  final double? best;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final negative = quiz.negativeMark > 0 ? ' · −${formatNumber(quiz.negativeMark)}' : '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SubjectThumb(subject: quiz.subject, size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz.title(lang.language),
                        style: AppTheme.heading(15, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${quiz.questionCount} ${lang.t('questions')} · ${quiz.minutes} ${lang.t('minutes_short')}$negative',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      if (best != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${lang.t('best')}: ${(best! * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.tealDark,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
              child: Text(lang.t('start_test')),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttemptRow extends StatelessWidget {
  const _AttemptRow({required this.attempt});

  final QuizAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final date = attempt.createdAt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.teal, width: 3),
            ),
            child: Text(
              '${(attempt.percent * 100).round()}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attempt.title(lang.language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatNumber(attempt.score)} / ${attempt.total}'
                  '${date == null ? '' : ' · ${date.day}/${date.month}/${date.year}'}',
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

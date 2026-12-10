import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/quiz.dart';
import '../services/quiz_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.quiz});

  final Quiz quiz;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> _questions = const [];
  List<int> _chosen = const [];
  int _index = 0;
  int _remaining = 0;
  Timer? _timer;
  DateTime _startedAt = DateTime.now();
  bool _loading = true;
  bool _error = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final questions = await QuizService.loadQuestions(widget.quiz.id);
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _chosen = List<int>.filled(questions.length, -1);
        _remaining = widget.quiz.minutes * 60;
        _startedAt = DateTime.now();
        _loading = false;
      });
      if (_remaining > 0 && questions.isNotEmpty) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = false;
    });
    _load();
  }

  void _tick() {
    if (!mounted) return;
    if (_remaining <= 1) {
      _timer?.cancel();
      setState(() => _remaining = 0);
      _submit(timeUp: true);
      return;
    }
    setState(() => _remaining--);
  }

  void _pick(int option) {
    setState(() {
      _chosen[_index] = _chosen[_index] == option ? -1 : option;
    });
  }

  Future<void> _submit({bool timeUp = false}) async {
    if (_submitting) return;
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _submitting = true);
    _timer?.cancel();

    final result = scoreQuiz(
      _chosen,
      [for (final q in _questions) q.answer],
      widget.quiz.negativeMark,
    );
    final seconds = DateTime.now().difference(_startedAt).inSeconds;
    var saved = true;
    try {
      await QuizService.saveAttempt(quiz: widget.quiz, result: result, seconds: seconds);
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    if (timeUp) messenger.showSnackBar(SnackBar(content: Text(lang.t('time_up'))));
    if (!saved) messenger.showSnackBar(SnackBar(content: Text(lang.t('err_saving'))));
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          quiz: widget.quiz,
          questions: _questions,
          chosen: List<int>.of(_chosen),
          result: result,
          seconds: seconds,
        ),
      ),
    );
  }

  Future<bool?> _ask(String title, String? body, String yes) {
    final lang = LanguageScope.read(context);
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(lang.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            child: Text(yes),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSubmit() async {
    final lang = LanguageScope.read(context);
    final unanswered = _chosen.where((c) => c < 0).length;
    final ok = await _ask(
      lang.t('submit_confirm'),
      unanswered > 0 ? '$unanswered ${lang.t('unanswered')}' : null,
      lang.t('submit'),
    );
    if (ok == true && mounted) await _submit();
  }

  Future<void> _confirmExit() async {
    if (_submitting) return;
    final lang = LanguageScope.read(context);
    final navigator = Navigator.of(context);
    final leave = await _ask(lang.t('exit_test'), null, lang.t('leave'));
    if (leave == true) {
      _timer?.cancel();
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final quiz = widget.quiz;

    if (_loading || _error || _questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          foregroundColor: AppColors.navy,
        ),
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: OutlinedButton(onPressed: _retry, child: Text(lang.t('retry'))),
                ),
        ),
      );
    }

    final question = _questions[_index];
    final options = question.options(lang.language);
    final answered = _chosen.where((c) => c >= 0).length;
    final isLast = _index == _questions.length - 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.card,
          surfaceTintColor: AppColors.card,
          foregroundColor: AppColors.navy,
          leading: IconButton(icon: const Icon(Icons.close), onPressed: _confirmExit),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                quiz.title(lang.language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Text(
                '${lang.t('question_word')} ${_index + 1} / ${_questions.length}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          actions: [
            if (quiz.minutes > 0)
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: AppColors.amberText),
                    const SizedBox(width: 4),
                    Text(
                      formatSeconds(_remaining),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _remaining < 60 ? const Color(0xFFB4423A) : const Color(0xFF6B4500),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: answered / _questions.length,
              minHeight: 4,
              backgroundColor: const Color(0xFFEEF0F4),
              color: AppColors.teal,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              question.text(lang.language),
              style: AppTheme.heading(18, weight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            for (var i = 0; i < options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OptionTile(
                  letter: String.fromCharCode(65 + i),
                  text: options[i],
                  selected: _chosen[_index] == i,
                  onTap: () => _pick(i),
                ),
              ),
            const SizedBox(height: 14),
            Text(
              lang.t('palette'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < _questions.length; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _index = i),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? AppColors.navy
                            : _chosen[i] >= 0
                                ? AppColors.teal
                                : const Color(0xFFEEF0F4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: i == _index || _chosen[i] >= 0
                              ? Colors.white
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
              ],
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
                Expanded(
                  child: OutlinedButton(
                    onPressed: _index > 0 && !_submitting
                        ? () => setState(() => _index--)
                        : null,
                    child: Text(lang.t('previous')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _submitting
                        ? null
                        : isLast
                            ? _confirmSubmit
                            : () => setState(() => _index++),
                    child: _submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          )
                        : Text(isLast ? lang.t('submit') : lang.t('next')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: selected ? AppColors.selected : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppColors.navy : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: selected ? AppColors.navy : const Color(0xFFEEF0F4),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: AppColors.text,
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

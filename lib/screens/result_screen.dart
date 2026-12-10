import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/quiz.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';
import 'quiz_screen.dart';

const _red = Color(0xFFB4423A);
const _redSoft = Color(0xFFFDECEA);

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.quiz,
    required this.questions,
    required this.chosen,
    required this.result,
    required this.seconds,
  });

  final Quiz quiz;
  final List<Question> questions;
  final List<int> chosen;
  final QuizScore result;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final percent = result.percent;
    final String messageKey;
    if (percent >= 0.8) {
      messageKey = 'result_great';
    } else if (percent >= 0.5) {
      messageKey = 'result_good';
    } else {
      messageKey = 'result_low';
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        foregroundColor: AppColors.navy,
        title: Text(
          lang.t('result_title'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  SizedBox(
                    width: 132,
                    height: 132,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: percent,
                          strokeWidth: 12,
                          backgroundColor: AppColors.tealSoft,
                          color: AppColors.teal,
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${(percent * 100).round()}%', style: AppTheme.heading(30)),
                              Text(
                                '${formatNumber(result.score)} / ${result.total}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    quiz.title(lang.language),
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(17, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lang.t(messageKey),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  _Stat(value: '${result.correct}', label: lang.t('correct'), color: AppColors.tealDark),
                  _Stat(value: '${result.wrong}', label: lang.t('wrong'), color: _red),
                  _Stat(value: '${result.skipped}', label: lang.t('skipped'), color: AppColors.textMuted),
                  _Stat(value: formatSeconds(seconds), label: lang.t('time'), color: AppColors.navy),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(lang.t('review_answers'), style: AppTheme.heading(17, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (var i = 0; i < questions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ReviewCard(
                number: i + 1,
                question: questions[i],
                chosen: i < chosen.length ? chosen[i] : -1,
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
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => QuizScreen(quiz: quiz)),
                  ),
                  child: Text(lang.t('retake')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(lang.t('done')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTheme.heading(19, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.number, required this.question, required this.chosen});

  final int number;
  final Question question;
  final int chosen;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final options = question.options(lang.language);
    final answer = question.answer;
    final isCorrect = chosen == answer;
    final isSkipped = chosen < 0;

    String optionText(int index) =>
        index >= 0 && index < options.length ? '${String.fromCharCode(65 + index)}. ${options[index]}' : '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '$number. ${question.text(lang.language)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                      color: AppColors.text,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isSkipped
                      ? Icons.remove_circle_outline
                      : isCorrect
                          ? Icons.check_circle
                          : Icons.cancel,
                  color: isSkipped
                      ? AppColors.textMuted
                      : isCorrect
                          ? AppColors.teal
                          : _red,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (isSkipped)
              _AnswerLine(
                label: lang.t('your_answer'),
                text: lang.t('not_answered'),
                background: const Color(0xFFEEF0F4),
                color: AppColors.textMuted,
              )
            else if (!isCorrect)
              _AnswerLine(
                label: lang.t('your_answer'),
                text: optionText(chosen),
                background: _redSoft,
                color: _red,
              ),
            _AnswerLine(
              label: lang.t('correct_answer'),
              text: optionText(answer),
              background: AppColors.tealSoft,
              color: const Color(0xFF173F3B),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${lang.t('explanation')}: ',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text),
                  ),
                  TextSpan(text: question.explanation(lang.language)),
                ],
              ),
              style: const TextStyle(fontSize: 13, height: 1.55, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.label,
    required this.text,
    required this.background,
    required this.color,
  });

  final String label;
  final String text;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(10)),
      child: Text(
        '$label: $text',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

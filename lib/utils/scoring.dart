class QuizScore {
  const QuizScore({
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.score,
  });

  final int correct;
  final int wrong;
  final int skipped;
  final double score;

  int get total => correct + wrong + skipped;

  double get percent => total == 0 ? 0 : (score / total).clamp(0, 1).toDouble();
}

/// [chosen] holds the picked option per question (-1 = not answered).
QuizScore scoreQuiz(List<int> chosen, List<int> answers, double negativeMark) {
  var correct = 0;
  var wrong = 0;
  var skipped = 0;
  for (var i = 0; i < answers.length; i++) {
    final pick = i < chosen.length ? chosen[i] : -1;
    if (pick < 0) {
      skipped++;
    } else if (pick == answers[i]) {
      correct++;
    } else {
      wrong++;
    }
  }
  return QuizScore(
    correct: correct,
    wrong: wrong,
    skipped: skipped,
    score: correct - wrong * negativeMark,
  );
}

/// 2 -> "2", 1.75 -> "1.75", 1.5 -> "1.5"
String formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
}

/// 125 -> "02:05"
String formatSeconds(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final minutes = (safe ~/ 60).toString().padLeft(2, '0');
  final rest = (safe % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}

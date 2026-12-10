import 'package:cloud_firestore/cloud_firestore.dart';

import '../l10n/app_strings.dart';
import 'course.dart' show pickText;

int _int(Object? value) => value is num ? value.toInt() : 0;
double _double(Object? value) => value is num ? value.toDouble() : 0;

class Quiz {
  Quiz(this.id, this._data);

  factory Quiz.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Quiz(doc.id, doc.data() ?? <String, dynamic>{});

  final String id;
  final Map<String, dynamic> _data;

  String title(AppLanguage language) => pickText(_data, 'title', language);
  Map<String, String> get titles => {
        'title_en': (_data['title_en'] as String?) ?? '',
        'title_as': (_data['title_as'] as String?) ?? '',
      };
  String get subject => (_data['subject'] as String?) ?? '';
  List<String> get exams =>
      ((_data['exams'] as List<dynamic>?) ?? const []).whereType<String>().toList();
  int get order => _int(_data['order']);
  int get minutes => _int(_data['minutes']);
  double get negativeMark => _double(_data['negativeMark']);
  int get questionCount => _int(_data['questionCount']);
  bool get published => _data['published'] != false;
}

class Question {
  Question(this.id, this._data);

  factory Question.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Question(doc.id, doc.data() ?? <String, dynamic>{});

  final String id;
  final Map<String, dynamic> _data;

  String text(AppLanguage language) => pickText(_data, 'question', language);
  String explanation(AppLanguage language) => pickText(_data, 'explanation', language);
  int get answer => _int(_data['answer']);

  List<String> options(AppLanguage language) {
    List<String> read(String key) =>
        ((_data[key] as List<dynamic>?) ?? const []).whereType<String>().toList();
    final english = read('options_en');
    final assamese = read('options_as');
    if (language == AppLanguage.assamese &&
        assamese.isNotEmpty &&
        assamese.length == english.length) {
      return assamese;
    }
    return english;
  }
}

class QuizAttempt {
  QuizAttempt(this.id, this._data);

  factory QuizAttempt.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      QuizAttempt(doc.id, doc.data() ?? <String, dynamic>{});

  final String id;
  final Map<String, dynamic> _data;

  String get quizId => (_data['quizId'] as String?) ?? '';
  String title(AppLanguage language) => pickText(_data, 'title', language);
  int get total => _int(_data['total']);
  double get score => _double(_data['score']);
  DateTime? get createdAt => (_data['createdAt'] as Timestamp?)?.toDate();

  double get percent => total == 0 ? 0 : (score / total).clamp(0, 1).toDouble();
}

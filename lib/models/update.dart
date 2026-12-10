import 'package:cloud_firestore/cloud_firestore.dart';

import '../l10n/app_strings.dart';
import 'course.dart' show pickText;

/// A current-affairs item (kind "news") or an exam notice (kind "notice").
class Update {
  Update(this.id, this._data);

  factory Update.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Update(doc.id, doc.data() ?? <String, dynamic>{});

  final String id;
  final Map<String, dynamic> _data;

  String get kind => (_data['kind'] as String?) ?? 'news';
  String get category => (_data['category'] as String?) ?? 'national';
  String get date => (_data['date'] as String?) ?? '';
  bool get published => _data['published'] != false;

  String title(AppLanguage language) => pickText(_data, 'title', language);
  String summary(AppLanguage language) => pickText(_data, 'summary', language);
  String body(AppLanguage language) => pickText(_data, 'body', language);

  bool matches(String query) {
    final q = query.toLowerCase();
    for (final field in ['title_en', 'title_as', 'summary_en', 'summary_as']) {
      if (((_data[field] as String?) ?? '').toLowerCase().contains(q)) return true;
    }
    return false;
  }
}

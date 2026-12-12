import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;

const Map<String, String> adminExams = {
  'apsc': 'APSC CCE',
  'adre': 'ADRE',
  'assam_police': 'Assam Police',
  'upsc': 'UPSC CSE',
  'ssc': 'SSC',
  'banking': 'Banking',
  'railway': 'Railway',
  'defence': 'Defence',
};

Future<bool> isCurrentUserAdmin() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return false;
  try {
    final doc = await _db.collection('admins').doc(uid).get();
    return doc.exists;
  } catch (_) {
    return false;
  }
}

Future<void> recalcCourse(String courseId) async {
  final ref = _db.collection('courses').doc(courseId);
  final lessons = await ref.collection('lessons').get();
  var minutes = 0;
  for (final l in lessons.docs) {
    minutes += (l.data()['minutes'] as num?)?.toInt() ?? 0;
  }
  await ref.update({'lessonCount': lessons.docs.length, 'totalMinutes': minutes});
}

Widget adminField(
  TextEditingController c,
  String label, {
  bool required = false,
  int lines = 1,
  bool number = false,
  String? helper,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      keyboardType: number
          ? TextInputType.number
          : (lines > 1 ? TextInputType.multiline : TextInputType.text),
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 2,
        border: const OutlineInputBorder(),
      ),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
          : null,
    ),
  );
}

/// Shows "Manage courses" only for admins.
class AdminCoursesTile extends StatelessWidget {
  const AdminCoursesTile({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: isCurrentUserAdmin(),
      builder: (context, snap) {
        if (snap.data != true) return const SizedBox.shrink();
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.edit_note),
            title: const Text('Manage courses'),
            subtitle: const Text('Admin: add courses and lessons'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminCoursesScreen()),
            ),
          ),
        );
      },
    );
  }
}

class AdminCoursesScreen extends StatelessWidget {
  const AdminCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage courses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CourseEditorScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New course'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _db.collection('courses').orderBy('order').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Error: ${snap.error}'),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No courses yet. Tap + New course.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final d = docs[i].data();
              final published = d['published'] != false;
              return Card(
                child: ListTile(
                  title: Text('${d['title_en'] ?? docs[i].id}'),
                  subtitle: Text(
                    '${d['lessonCount'] ?? 0} lessons · ${published ? 'Published' : 'Hidden'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CourseEditorScreen(courseId: docs[i].id),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CourseEditorScreen extends StatefulWidget {
  const CourseEditorScreen({super.key, this.courseId});
  final String? courseId;

  @override
  State<CourseEditorScreen> createState() => _CourseEditorScreenState();
}

class _CourseEditorScreenState extends State<CourseEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _titleEn = TextEditingController();
  final _titleAs = TextEditingController();
  final _descEn = TextEditingController();
  final _descAs = TextEditingController();
  final _subject = TextEditingController();
  final _order = TextEditingController(text: '10');
  final Set<String> _exams = {};
  bool _published = true;
  bool _saving = false;
  late bool _loading;
  String? _id;

  @override
  void initState() {
    super.initState();
    _id = widget.courseId;
    _loading = _id != null;
    if (_id != null) _load();
  }

  @override
  void dispose() {
    for (final c in [_titleEn, _titleAs, _descEn, _descAs, _subject, _order]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final doc = await _db.collection('courses').doc(_id).get();
    final d = doc.data() ?? <String, dynamic>{};
    _titleEn.text = '${d['title_en'] ?? ''}';
    _titleAs.text = '${d['title_as'] ?? ''}';
    _descEn.text = '${d['description_en'] ?? ''}';
    _descAs.text = '${d['description_as'] ?? ''}';
    _subject.text = '${d['subject'] ?? ''}';
    _order.text = '${d['order'] ?? 10}';
    _exams
      ..clear()
      ..addAll(List<String>.from(d['exams'] ?? const <String>[]));
    _published = d['published'] != false;
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _slug(String s) {
    final base = s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return base.isEmpty ? 'course' : base;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_exams.isEmpty) {
      _snack('Pick at least one exam');
      return;
    }
    setState(() => _saving = true);
    try {
      final col = _db.collection('courses');
      var id = _id;
      final isNew = id == null;
      if (id == null) {
        id = _slug(_titleEn.text);
        if ((await col.doc(id).get()).exists) {
          id = '$id-${DateTime.now().millisecondsSinceEpoch % 100000}';
        }
      }
      final data = <String, dynamic>{
        'title_en': _titleEn.text.trim(),
        'title_as': _titleAs.text.trim(),
        'description_en': _descEn.text.trim(),
        'description_as': _descAs.text.trim(),
        'subject': _subject.text.trim(),
        'exams': _exams.toList(),
        'order': int.tryParse(_order.text.trim()) ?? 10,
        'published': _published,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (isNew) {
        data['lessonCount'] = 0;
        data['totalMinutes'] = 0;
        data['createdAt'] = FieldValue.serverTimestamp();
      }
      await col.doc(id).set(data, SetOptions(merge: true));
      if (!mounted) return;
      setState(() => _id = id);
      _snack(isNew ? 'Course created. Now add lessons below.' : 'Saved');
    } catch (e) {
      if (mounted) _snack('Could not save: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final id = _id;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this course?'),
        content: const Text(
          'The course and all its lessons will be deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    final ref = _db.collection('courses').doc(id);
    final lessons = await ref.collection('lessons').get();
    final batch = _db.batch();
    for (final l in lessons.docs) {
      batch.delete(l.reference);
    }
    batch.delete(ref);
    await batch.commit();
    if (mounted) Navigator.of(context).pop();
  }

  void _openLesson(String courseId, String? lessonId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonEditorScreen(courseId: courseId, lessonId: lessonId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = _id;
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? 'New course' : 'Edit course'),
        actions: [
          if (id != null)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete course',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                children: [
                  adminField(_titleEn, 'Title (English)', required: true),
                  adminField(_titleAs, 'Title (Assamese)', required: true),
                  adminField(_descEn, 'Short description (English)', lines: 3),
                  adminField(_descAs, 'Short description (Assamese)', lines: 3),
                  adminField(
                    _subject,
                    'Subject',
                    required: true,
                    helper: 'e.g. polity, assam_history, geography, economy, reasoning, gk',
                  ),
                  adminField(_order, 'Order (smaller number shows first)', number: true),
                  const Text('Exams', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in adminExams.entries)
                        FilterChip(
                          label: Text(e.value),
                          selected: _exams.contains(e.key),
                          onSelected: (v) => setState(() {
                            if (v) {
                              _exams.add(e.key);
                            } else {
                              _exams.remove(e.key);
                            }
                          }),
                        ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Published (visible to users)'),
                    value: _published,
                    onChanged: (v) => setState(() => _published = v),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(
                      _saving ? 'Saving…' : (id == null ? 'Create course' : 'Save course'),
                    ),
                  ),
                  if (id != null) ...[
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Lessons',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openLesson(id, null),
                          icon: const Icon(Icons.add),
                          label: const Text('Add lesson'),
                        ),
                      ],
                    ),
                    _LessonList(courseId: id, onOpen: (lessonId) => _openLesson(id, lessonId)),
                  ],
                ],
              ),
            ),
    );
  }
}

class _LessonList extends StatelessWidget {
  const _LessonList({required this.courseId, required this.onOpen});
  final String courseId;
  final void Function(String lessonId) onOpen;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _db
          .collection('courses')
          .doc(courseId)
          .collection('lessons')
          .orderBy('order')
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Text('Error: ${snap.error}');
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final docs = snap.data!.docs;
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('No lessons yet. Tap + Add lesson.'),
          );
        }
        return Column(
          children: [
            for (final l in docs)
              Card(
                child: ListTile(
                  title: Text('${l.data()['order'] ?? ''}. ${l.data()['title_en'] ?? l.id}'),
                  subtitle: Text(
                    '${l.data()['module_en'] ?? ''} · ${l.data()['minutes'] ?? 0} min',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onOpen(l.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

class LessonEditorScreen extends StatefulWidget {
  const LessonEditorScreen({super.key, required this.courseId, this.lessonId});
  final String courseId;
  final String? lessonId;

  @override
  State<LessonEditorScreen> createState() => _LessonEditorScreenState();
}

class _LessonEditorScreenState extends State<LessonEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _moduleEn = TextEditingController();
  final _moduleAs = TextEditingController();
  final _titleEn = TextEditingController();
  final _titleAs = TextEditingController();
  final _bodyEn = TextEditingController();
  final _bodyAs = TextEditingController();
  final _minutes = TextEditingController(text: '10');
  final _order = TextEditingController(text: '1');
  bool _loading = true;
  bool _saving = false;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('courses').doc(widget.courseId).collection('lessons');

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_moduleEn, _moduleAs, _titleEn, _titleAs, _bodyEn, _bodyAs, _minutes, _order]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final lessonId = widget.lessonId;
    if (lessonId != null) {
      final d = (await _col.doc(lessonId).get()).data() ?? <String, dynamic>{};
      _moduleEn.text = '${d['module_en'] ?? ''}';
      _moduleAs.text = '${d['module_as'] ?? ''}';
      _titleEn.text = '${d['title_en'] ?? ''}';
      _titleAs.text = '${d['title_as'] ?? ''}';
      _bodyEn.text = '${d['body_en'] ?? ''}';
      _bodyAs.text = '${d['body_as'] ?? ''}';
      _minutes.text = '${d['minutes'] ?? 10}';
      _order.text = '${d['order'] ?? 1}';
    } else {
      final count = (await _col.get()).docs.length;
      _order.text = '${count + 1}';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final lessonId = widget.lessonId;
      final ref = lessonId == null ? _col.doc() : _col.doc(lessonId);
      await ref.set({
        'module_en': _moduleEn.text.trim(),
        'module_as': _moduleAs.text.trim(),
        'title_en': _titleEn.text.trim(),
        'title_as': _titleAs.text.trim(),
        'body_en': _bodyEn.text.trim(),
        'body_as': _bodyAs.text.trim(),
        'minutes': int.tryParse(_minutes.text.trim()) ?? 10,
        'order': int.tryParse(_order.text.trim()) ?? 1,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await recalcCourse(widget.courseId);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) _snack('Could not save: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final lessonId = widget.lessonId;
    if (lessonId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this lesson?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await _col.doc(lessonId).delete();
    await recalcCourse(widget.courseId);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lessonId == null ? 'New lesson' : 'Edit lesson'),
        actions: [
          if (widget.lessonId != null)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete lesson',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                children: [
                  adminField(_moduleEn, 'Module / chapter (English)', helper: 'e.g. Module 1: Basics'),
                  adminField(_moduleAs, 'Module / chapter (Assamese)'),
                  adminField(_titleEn, 'Lesson title (English)', required: true),
                  adminField(_titleAs, 'Lesson title (Assamese)', required: true),
                  adminField(
                    _bodyEn,
                    'Notes (English)',
                    required: true,
                    lines: 10,
                    helper: 'Start a line with ## for a heading, and with - for a bullet point.',
                  ),
                  adminField(_bodyAs, 'Notes (Assamese)', required: true, lines: 10),
                  Row(
                    children: [
                      Expanded(child: adminField(_minutes, 'Minutes', number: true)),
                      const SizedBox(width: 12),
                      Expanded(child: adminField(_order, 'Order', number: true)),
                    ],
                  ),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Saving…' : 'Save lesson'),
                  ),
                ],
              ),
            ),
    );
  }
}

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/updates_service.dart';
import '../theme/app_colors.dart';
import '../utils/date_format.dart';
import '../utils/dates.dart';

const newsCategories = [
  'national',
  'assam',
  'international',
  'economy',
  'schemes',
  'scitech',
  'editorial',
];

class AddUpdateScreen extends StatefulWidget {
  const AddUpdateScreen({super.key, required this.kind});

  /// "news" or "notice"
  final String kind;

  @override
  State<AddUpdateScreen> createState() => _AddUpdateScreenState();
}

class _AddUpdateScreenState extends State<AddUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _kind = widget.kind;
  String _category = newsCategories.first;
  final _date = TextEditingController(text: dayKey(DateTime.now()));
  final _titleEn = TextEditingController();
  final _titleAs = TextEditingController();
  final _summaryEn = TextEditingController();
  final _summaryAs = TextEditingController();
  final _bodyEn = TextEditingController();
  final _bodyAs = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_date, _titleEn, _titleAs, _summaryEn, _summaryAs, _bodyEn, _bodyAs]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await UpdatesService.add({
        'kind': _kind,
        'category': _kind == 'notice' ? 'notice' : _category,
        'date': _date.text.trim(),
        'title_en': _titleEn.text.trim(),
        'title_as': _titleAs.text.trim(),
        'summary_en': _summaryEn.text.trim(),
        'summary_as': _summaryAs.text.trim(),
        'body_en': _bodyEn.text.trim(),
        'body_as': _bodyAs.text.trim(),
      });
      messenger.showSnackBar(SnackBar(content: Text(lang.t('published_ok'))));
      navigator.pop(true);
    } on FirebaseException catch (error) {
      final key = error.code == 'permission-denied' ? 'err_permission' : 'err_generic';
      messenger.showSnackBar(SnackBar(content: Text(lang.t(key))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(lang.t('err_generic'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        foregroundColor: AppColors.navy,
        title: Text(
          _kind == 'notice' ? lang.t('add_notice') : lang.t('add_news'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'news', label: Text(lang.t('kind_news'))),
                  ButtonSegment(value: 'notice', label: Text(lang.t('kind_notice'))),
                ],
                selected: {_kind},
                onSelectionChanged: (choice) => setState(() => _kind = choice.first),
              ),
              const SizedBox(height: 16),
              if (_kind == 'news') ...[
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: _decoration(lang.t('category')),
                  items: [
                    for (final c in newsCategories)
                      DropdownMenuItem(value: c, child: Text(lang.t('cat_$c'))),
                  ],
                  onChanged: (value) => setState(() => _category = value ?? _category),
                ),
                const SizedBox(height: 14),
              ],
              _Field(
                controller: _date,
                label: lang.t('date_field'),
                validator: (v) => isDayKey((v ?? '').trim()) ? null : lang.t('err_date'),
              ),
              _Field(
                controller: _titleEn,
                label: lang.t('title_en'),
                validator: (v) => (v ?? '').trim().isEmpty ? lang.t('err_required') : null,
              ),
              _Field(controller: _titleAs, label: lang.t('title_as')),
              _Field(controller: _summaryEn, label: lang.t('summary_en'), lines: 2),
              _Field(controller: _summaryAs, label: lang.t('summary_as'), lines: 2),
              Text(
                lang.t('body_hint'),
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              _Field(controller: _bodyEn, label: lang.t('body_en'), lines: 8),
              _Field(controller: _bodyAs, label: lang.t('body_as'), lines: 8),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _busy ? null : _publish,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : Text(lang.t('publish')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration _decoration(String label) {
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: Color(0xFFDDE1E8), width: 1.5),
  );
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: AppColors.card,
    alignLabelWithHint: true,
    border: border,
    enabledBorder: border,
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: AppColors.teal, width: 1.5),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.validator,
    this.lines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        validator: validator,
        minLines: lines,
        maxLines: lines == 1 ? 1 : null,
        keyboardType: lines == 1 ? TextInputType.text : TextInputType.multiline,
        decoration: _decoration(label),
      ),
    );
  }
}

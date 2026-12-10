import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/exam.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class ExamSelectScreen extends StatefulWidget {
  const ExamSelectScreen({
    super.key,
    this.initial = const [],
    this.editing = false,
  });

  final List<String> initial;
  final bool editing;

  @override
  State<ExamSelectScreen> createState() => _ExamSelectScreenState();
}

class _ExamSelectScreenState extends State<ExamSelectScreen> {
  late final Set<String> _selected = {...widget.initial};
  bool _busy = false;

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  Future<void> _save() async {
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    if (_selected.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(lang.t('err_pick_exam'))));
      return;
    }
    setState(() => _busy = true);
    try {
      final ordered = [
        for (final exam in allExams)
          if (_selected.contains(exam.id)) exam.id,
      ];
      await ProfileService.saveExams(ordered);
      if (!mounted) return;
      if (widget.editing) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const MainShell()),
          (_) => false,
        );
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
    final buttonText = widget.editing
        ? lang.t('save')
        : '${lang.t('continue')} · ${_selected.length} ${lang.t('selected')}';

    return Scaffold(
      appBar: widget.editing
          ? AppBar(
              backgroundColor: AppColors.background,
              surfaceTintColor: AppColors.background,
              foregroundColor: AppColors.navy,
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(lang.t('exam_title'), style: AppTheme.heading(24)),
              const SizedBox(height: 8),
              Text(
                lang.t('exam_hint'),
                style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.45,
                  children: [
                    for (var i = 0; i < allExams.length; i++)
                      _ExamTile(
                        exam: allExams[i],
                        colorIndex: i,
                        selected: _selected.contains(allExams[i].id),
                        onTap: () => _toggle(allExams[i].id),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : Text(buttonText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamTile extends StatelessWidget {
  const _ExamTile({
    required this.exam,
    required this.colorIndex,
    required this.selected,
    required this.onTap,
  });

  final Exam exam;
  final int colorIndex;
  final bool selected;
  final VoidCallback onTap;

  static const _badgeBg = [AppColors.amberSoft, AppColors.tealSoft, Color(0xFFEAEEF5)];
  static const _badgeFg = [AppColors.amberText, AppColors.tealDark, AppColors.navy];

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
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
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _badgeBg[colorIndex % 3],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      exam.short,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _badgeFg[colorIndex % 3],
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exam.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
              if (selected)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(Icons.check_circle, color: AppColors.navy, size: 22),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

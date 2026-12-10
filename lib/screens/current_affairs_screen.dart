import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/update.dart';
import '../services/updates_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import 'add_update_screen.dart';
import 'update_detail_screen.dart';

class UpdatesData {
  const UpdatesData(this.items, this.isAdmin);
  final List<Update> items;
  final bool isAdmin;
}

class CurrentAffairsScreen extends StatefulWidget {
  const CurrentAffairsScreen({super.key});

  @override
  State<CurrentAffairsScreen> createState() => _CurrentAffairsScreenState();
}

class _CurrentAffairsScreenState extends State<CurrentAffairsScreen> {
  late Future<UpdatesData> _future = _load();
  String _category = 'all';
  bool _uploading = false;

  Future<UpdatesData> _load() async {
    final items = await UpdatesService.loadAll();
    final admin = await UpdatesService.isAdmin();
    return UpdatesData(items.where((u) => u.kind == 'news').toList(), admin);
  }

  void _refresh() => setState(() => _future = _load());

  Future<void> _add() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddUpdateScreen(kind: 'news')),
    );
    if (mounted) _refresh();
  }

  Future<void> _uploadSamples() async {
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _uploading = true);
    try {
      await UpdatesService.uploadSamples();
      messenger.showSnackBar(SnackBar(content: Text(lang.t('uploaded_updates'))));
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

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return FutureBuilder<UpdatesData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final Widget body;
        if (snapshot.connectionState != ConnectionState.done) {
          body = const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError || data == null) {
          body = Center(
            child: OutlinedButton(onPressed: _refresh, child: Text(lang.t('retry'))),
          );
        } else if (data.items.isEmpty) {
          body = Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    lang.t('no_news'),
                    style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
                  ),
                  if (data.isAdmin) ...[
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: _uploading ? null : _uploadSamples,
                      child: Text(lang.t('upload_updates')),
                    ),
                  ],
                ],
              ),
            ),
          );
        } else {
          final shown = _category == 'all'
              ? data.items
              : data.items.where((u) => u.category == _category).toList();
          final children = <Widget>[];
          String? lastDate;
          for (final item in shown) {
            if (item.date != lastDate) {
              lastDate = item.date;
              children.add(Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                child: Text(
                  prettyDate(item.date, lang.t),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ));
            }
            children.add(Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: UpdateCard(update: item),
            ));
          }
          body = Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    for (final c in ['all', ...newsCategories])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(lang.t(c == 'all' ? 'all' : 'cat_$c')),
                          selected: _category == c,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                    children: children,
                  ),
                ),
              ),
            ],
          );
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            foregroundColor: AppColors.navy,
            title: Text(
              lang.t('current_affairs'),
              style: AppTheme.heading(18, weight: FontWeight.w700),
            ),
          ),
          floatingActionButton: data != null && data.isAdmin
              ? FloatingActionButton.extended(
                  onPressed: _add,
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: Text(lang.t('add_news')),
                )
              : null,
          body: body,
        );
      },
    );
  }
}

class UpdateCard extends StatelessWidget {
  const UpdateCard({super.key, required this.update});

  final Update update;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final summary = update.summary(lang.language);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => UpdateDetailScreen(update: update)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                updateLabel(update, lang),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.amberText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                update.title(lang.language),
                style: AppTheme.heading(16, weight: FontWeight.w700),
              ),
              if (summary.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

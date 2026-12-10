import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/updates_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import 'add_update_screen.dart';
import 'current_affairs_screen.dart';
import 'update_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<UpdatesData> _future = _load();
  bool _uploading = false;

  Future<UpdatesData> _load() async {
    final items = await UpdatesService.loadAll();
    final admin = await UpdatesService.isAdmin();
    return UpdatesData(items.where((u) => u.kind == 'notice').toList(), admin);
  }

  void _refresh() => setState(() => _future = _load());

  Future<void> _add() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddUpdateScreen(kind: 'notice')),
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
                    lang.t('no_notices'),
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
          body = RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
              children: [
                for (final item in data.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => UpdateDetailScreen(update: item),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.amberSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.campaign_outlined,
                                  color: AppColors.amberText,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title(lang.language),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.summary(lang.language),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      prettyDate(item.date, lang.t),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            foregroundColor: AppColors.navy,
            title: Text(
              lang.t('notifications'),
              style: AppTheme.heading(18, weight: FontWeight.w700),
            ),
          ),
          floatingActionButton: data != null && data.isAdmin
              ? FloatingActionButton.extended(
                  onPressed: _add,
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: Text(lang.t('add_notice')),
                )
              : null,
          body: body,
        );
      },
    );
  }
}

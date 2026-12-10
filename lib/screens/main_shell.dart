import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'tab_placeholder.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    try {
      final profile = await ProfileService.load();
      if (!mounted) return;
      setState(() => _profile = profile);
    } catch (_) {
      // Keep showing the screen; the profile simply stays empty.
    }
  }

  void _openTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            HomeScreen(profile: _profile, onOpenTab: _openTab),
            const TabPlaceholder(titleKey: 'nav_courses', icon: Icons.menu_book_outlined),
            const TabPlaceholder(titleKey: 'nav_practice', icon: Icons.fact_check_outlined),
            const TabPlaceholder(titleKey: 'nav_progress', icon: Icons.insert_chart_outlined),
            ProfileScreen(profile: _profile, onProfileChanged: _reload),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _openTab,
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.tealSoft,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: lang.t('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: lang.t('nav_courses'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.fact_check_outlined),
            selectedIcon: const Icon(Icons.fact_check),
            label: lang.t('nav_practice'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.insert_chart_outlined),
            selectedIcon: const Icon(Icons.insert_chart),
            label: lang.t('nav_progress'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: lang.t('nav_profile'),
          ),
        ],
      ),
    );
  }
}

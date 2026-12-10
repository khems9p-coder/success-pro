import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/course.dart';
import '../services/course_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import 'course_detail_screen.dart';
import 'courses_screen.dart';
import 'home_screen.dart';
import 'practice_screen.dart';
import 'profile_screen.dart';
import 'tab_placeholder.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  int _version = 0;
  UserProfile? _profile;
  StudyStats _stats = const StudyStats();

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    try {
      final profile = await ProfileService.load();
      if (mounted) setState(() => _profile = profile);
    } catch (_) {
      // Keep the last profile we had.
    }
    try {
      final stats = await CourseService.loadStats();
      if (mounted) {
        setState(() {
          _stats = stats;
          _version++;
        });
      }
    } catch (_) {
      // Keep the last stats we had.
    }
  }

  Future<void> _openCourse(Course course) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CourseDetailScreen(course: course)),
    );
    await _reload();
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
            HomeScreen(
              profile: _profile,
              stats: _stats,
              onOpenTab: _openTab,
              onOpenCourse: _openCourse,
            ),
            CoursesScreen(
              profile: _profile,
              version: _version,
              onStudyChanged: _reload,
            ),
            PracticeScreen(profile: _profile, version: _version, onChanged: _reload),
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

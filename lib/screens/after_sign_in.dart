import 'package:material_ui/material_ui.dart';

import '../services/profile_service.dart';
import 'exam_select_screen.dart';
import 'main_shell.dart';

/// Shows exam selection if the student hasn't picked exams yet,
/// otherwise the main app with the bottom navigation bar.
class AfterSignIn extends StatefulWidget {
  const AfterSignIn({super.key});

  @override
  State<AfterSignIn> createState() => _AfterSignInState();
}

class _AfterSignInState extends State<AfterSignIn> {
  late final Future<UserProfile?> _profile = ProfileService.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final profile = snapshot.data;
        if (!snapshot.hasError &&
            (profile == null || profile.targetExams.isEmpty)) {
          return const ExamSelectScreen();
        }
        return const MainShell();
      },
    );
  }
}

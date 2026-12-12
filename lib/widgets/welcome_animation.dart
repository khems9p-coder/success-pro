import 'package:material_ui/material_ui.dart';

class WelcomeAnimation extends StatefulWidget {
  const WelcomeAnimation({super.key, required this.next});
  final Widget next;

  @override
  State<WelcomeAnimation> createState() => _WelcomeAnimationState();
}

class _WelcomeAnimationState extends State<WelcomeAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..forward();
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.7, end: 1).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
    );
    Future.delayed(const Duration(milliseconds: 3600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, _, _) => widget.next,
          transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF172B4D),
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE9B65A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.menu_book, size: 48, color: Color(0xFF172B4D)),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Success Pro',
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your APSC handbook. Your success.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFE9B65A), fontSize: 16),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Small steps every day lead to big results.\nসৰু সৰু পদক্ষেপই ডাঙৰ সফলতাৰ বাট।',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFD6DCE8), fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'guide_data.dart';

const Color _navy = Color(0xFF172B4D);
const Color _teal = Color(0xFF2C8C83);
const Color _grey = Color(0xFF6B7280);

Widget guideLine(GuideText t) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('• ${t.en}'),
        Padding(
          padding: const EdgeInsets.only(left: 12, top: 2),
          child: Text(t.asm, style: const TextStyle(color: _grey, fontSize: 13)),
        ),
      ],
    ),
  );
}

Widget guideSection(String title, List<GuideText> items, IconData icon) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: _teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _navy)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final t in items) guideLine(t),
        ],
      ),
    ),
  );
}

class ExamGuideScreen extends StatelessWidget {
  const ExamGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exam Guide')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Your complete guide to Assam government exams',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _navy)),
          const SizedBox(height: 4),
          const Text('অসমৰ চৰকাৰী পৰীক্ষাৰ সম্পূৰ্ণ পথ-নিৰ্দেশিকা', style: TextStyle(color: _grey)),
          const SizedBox(height: 16),
          Card(
            color: _navy,
            child: ListTile(
              leading: const Icon(Icons.alt_route, color: Colors.white),
              title: const Text('Path Finder',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              subtitle: const Text('Not sure where to start? Answer two questions.',
                  style: TextStyle(color: Colors.white70)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const PathFinderScreen())),
            ),
          ),
          const SizedBox(height: 12),
          for (final e in guideExams)
            Card(
              child: ListTile(
                title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${e.conductedBy}\n${e.summary.en}'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => ExamDetailScreen(exam: e))),
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            'Eligibility, dates and vacancies change every cycle. Always confirm them in the official notification.',
            style: TextStyle(color: _grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class ExamDetailScreen extends StatelessWidget {
  const ExamDetailScreen({super.key, required this.exam});
  final GuideExam exam;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(exam.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          guideSection('Overview', [exam.summary], Icons.info_outline),
          guideSection('Who can apply', [exam.whoFor], Icons.how_to_reg),
          guideSection('Job profile', exam.jobs, Icons.work_outline),
          guideSection('Syllabus and pattern', exam.syllabus, Icons.menu_book),
          guideSection('How often it happens', [exam.frequency], Icons.event),
          guideSection('Salary', [exam.salary], Icons.payments_outlined),
          guideSection('Perks and allowances', exam.perks, Icons.card_giftcard),
          guideSection('How to approach', exam.approach, Icons.flag_outlined),
          guideSection('Week-by-week plan', exam.weekPlan, Icons.calendar_month),
          const SizedBox(height: 8),
          const Text(
            'Confirm eligibility, dates and vacancies in the official notification before you apply.',
            style: TextStyle(color: _grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class PathFinderScreen extends StatefulWidget {
  const PathFinderScreen({super.key});

  @override
  State<PathFinderScreen> createState() => _PathFinderScreenState();
}

class _PathFinderScreenState extends State<PathFinderScreen> {
  static const _goals = ['Officer', 'Government job', 'Police'];
  static const _edu = ['Class 8', 'HSLC (Class 10)', 'Graduate'];
  String? _goal;
  String? _education;

  GuideExam _exam(String id) => guideExams.firstWhere((e) => e.id == id);

  ({GuideExam exam, GuideText note})? _recommend() {
    final goal = _goal;
    final edu = _education;
    if (goal == null || edu == null) return null;
    if (goal == 'Police') {
      return (
        exam: _exam('police'),
        note: const GuideText(
          'Police recruitment has physical tests, so start training first.',
          'পুলিচ নিয়োগত শাৰীৰিক পৰীক্ষা থাকে, গতিকে প্ৰশিক্ষণ প্ৰথমে আৰম্ভ কৰক।',
        ),
      );
    }
    if (goal == 'Officer') {
      return (
        exam: _exam('apsc'),
        note: edu == 'Graduate'
            ? const GuideText(
                'Your graduate degree fits the APSC requirement. Start the NCERT basics now.',
                'আপোনাৰ স্নাতক ডিগ্ৰী APSCৰ বাবে উপযুক্ত। NCERTৰ মূল কথাৰ পৰা আৰম্ভ কৰক।',
              )
            : const GuideText(
                'APSC usually needs a graduate degree. Check the notification, and meanwhile target ADRE or Police to start earning.',
                'APSCত সাধাৰণতে স্নাতক লাগে। বিজ্ঞপ্তি চাওক, আৰু ইতিমধ্যে ADRE বা পুলিচৰ বাবেও প্ৰস্তুতি লওক।',
              ),
      );
    }
    return (
      exam: _exam('adre'),
      note: edu == 'Graduate'
          ? const GuideText(
              'As a graduate, check the Grade III posts you qualify for.',
              'স্নাতক হিচাপে শ্ৰেণী III ৰ যোগ্য পদবোৰ চাওক।',
            )
          : const GuideText(
              'Grade IV or Grade III depends on your qualification. Check which post you qualify for.',
              'শ্ৰেণী IV বা III আপোনাৰ যোগ্যতাৰ ওপৰত নিৰ্ভৰ কৰে। কোনটো পদৰ বাবে যোগ্য চাওক।',
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rec = _recommend();
    return Scaffold(
      appBar: AppBar(title: const Text('Path Finder')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('1. What do you want to become?',
              style: TextStyle(fontWeight: FontWeight.w700, color: _navy)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in _goals)
                ChoiceChip(
                  label: Text(g),
                  selected: _goal == g,
                  onSelected: (_) => setState(() => _goal = g),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('2. Your highest education',
              style: TextStyle(fontWeight: FontWeight.w700, color: _navy)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in _edu)
                ChoiceChip(
                  label: Text(e),
                  selected: _education == e,
                  onSelected: (_) => setState(() => _education = e),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (rec == null)
            const Text('Choose one option from each question to see your path.',
                style: TextStyle(color: _grey))
          else ...[
            Card(
              color: _teal.withValues(alpha: 0.12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your recommended exam',
                        style: TextStyle(color: _grey, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(rec.exam.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _navy)),
                    const SizedBox(height: 8),
                    Text(rec.note.en),
                    const SizedBox(height: 4),
                    Text(rec.note.asm, style: const TextStyle(color: _grey, fontSize: 13)),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ExamDetailScreen(exam: rec.exam)),
                      ),
                      child: const Text('Open full guide'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            guideSection('Your roadmap', generalRoadmap, Icons.route),
          ],
        ],
      ),
    );
  }
}

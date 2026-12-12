import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

Future<void> resetMyProgress() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  final db = FirebaseFirestore.instance;
  final user = db.collection('users').doc(uid);
  for (final sub in ['progress', 'daily', 'attempts']) {
    final snap = await user.collection(sub).get();
    final docs = snap.docs;
    for (var i = 0; i < docs.length; i += 400) {
      final batch = db.batch();
      for (final d in docs.skip(i).take(400)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }
}

class ResetProgressTile extends StatelessWidget {
  const ResetProgressTile({super.key, this.onReset});
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.restart_alt),
        title: const Text('Reset progress'),
        subtitle: const Text('Clears your lessons, study minutes and test history'),
        onTap: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('Reset all progress?'),
              content: const Text('This cannot be undone. Your account stays.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
              ],
            ),
          );
          if (ok != true) return;
          await resetMyProgress();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Progress reset')),
          );
          onReset?.call();
        },
      ),
    );
  }
}

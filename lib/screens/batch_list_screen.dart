import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/db.dart';
import 'student_list_screen.dart';

class BatchListScreen extends StatelessWidget {
  const BatchListScreen({super.key});

  Future<void> _addBatch(BuildContext context) async {
    final name = TextEditingController();
    final subject = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New batch'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Batch name')),
          TextField(
              controller: subject,
              decoration: const InputDecoration(labelText: 'Subject')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await Db.addBatch(name.text.trim(), subject.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Batches'), actions: [
        IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut()),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addBatch(context),
        icon: const Icon(Icons.add),
        label: const Text('Batch'),
      ),
      body: StreamBuilder(
        stream: Db.batches(),
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty)
            return const Center(
                child: Text('No batches yet. Tap + to add one.'));
          return ListView(
            children: docs.map((d) {
              final m = d.data();
              return ListTile(
                leading: const Icon(Icons.school),
                title: Text(m['name'] ?? ''),
                subtitle: Text(m['subject'] ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    final sure = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Delete batch?'),
                        content: const Text('Students in it are not deleted.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('No')),
                          TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete')),
                        ],
                      ),
                    );
                    if (sure == true) Db.deleteBatch(d.id);
                  },
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => StudentListScreen(
                          batchId: d.id, batchName: m['name'] ?? '')),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

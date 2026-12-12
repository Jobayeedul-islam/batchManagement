import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/db.dart';
import 'student_form.dart';
import 'student_detail.dart';

class StudentListScreen extends StatelessWidget {
  final String batchId, batchName;
  const StudentListScreen({super.key, required this.batchId, required this.batchName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(batchName)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => StudentForm(batchId: batchId))),
        icon: const Icon(Icons.person_add),
       label: const Text('Student'),
      ),
      body: StreamBuilder(
        stream: Db.studentsOf(batchId),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!.docs.map(Student.fromDoc).toList()
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          if (list.isEmpty) return const Center(child: Text('No students yet.'));
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => ListTile(
              leading: CircleAvatar(child: Text(list[i].name.isEmpty ? '?' : list[i].name[0].toUpperCase())),
              title: Text(list[i].name),
              subtitle: Text('ID: ${list[i].studentId}'),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => StudentDetail(uid: list[i].uid))),
            ),
          );
        },
      ),
    );
  }
}

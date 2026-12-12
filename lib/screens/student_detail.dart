import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/db.dart';
import '../widgets/payment_grid.dart';
import 'student_form.dart';

class StudentDetail extends StatelessWidget {
  final String uid;
  const StudentDetail({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Db.student(uid),
      builder: (context, snap) {
        if (!snap.hasData)
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        if (!snap.data!.exists)
          return const Scaffold(body: Center(child: Text('Student removed')));
        final s = Student.fromDoc(snap.data!);
        return Scaffold(
          appBar: AppBar(title: Text(s.name), actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          StudentForm(batchId: s.batchId, existing: s))),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final sure = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete student?'),
                    content: const Text('Data will be removed.'),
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
                if (sure == true) {
                  await Db.deleteStudent(s.uid);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
          ]),
          body: StudentInfo(student: s, editable: true),
        );
      },
    );
  }
}

class StudentInfo extends StatelessWidget {
  final Student student;
  final bool editable;
  const StudentInfo({super.key, required this.student, required this.editable});

  @override
  Widget build(BuildContext context) {
    Widget row(IconData i, String l, String v) => ListTile(
        leading: Icon(i), title: Text(v.isEmpty ? '-' : v), subtitle: Text(l));
    return ListView(padding: const EdgeInsets.all(10), children: [
      row(Icons.school, 'Student ID', student.studentId),
      const Divider(),
      row(Icons.person, 'Name', student.name),
      const Divider(),
      row(Icons.phone, 'WhatsApp', student.whatsapp),
      const Divider(),
      row(Icons.person, "Parent's name", student.parentName),
      const Divider(),
      row(Icons.phone, "Parent's phone", student.parentPhone),
      const Divider(),
      const Padding(
        padding: EdgeInsets.all(10),
        child: Text('Fees paid',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),
      Padding(
          padding: const EdgeInsets.all(10),
          child: PaymentGrid(student: student, editable: editable)),
    ]);
  }
}

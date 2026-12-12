import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/db.dart';
import 'student_detail.dart';

class StudentHome extends StatelessWidget {
  final String uid;
  const StudentHome({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Details'), actions: [
        IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut()),
      ]),
      body: StreamBuilder(
        stream: Db.student(uid),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (!snap.data!.exists) return const Center(child: Text('No record found. Contact your teacher.'));
          return StudentInfo(student: Student.fromDoc(snap.data!), editable: false);
        },
      ),
    );
  }
}

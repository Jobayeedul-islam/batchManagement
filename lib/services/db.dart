import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/student.dart';

/// Students log in with "<studentId>@batch.app" + a password set by the teacher.
String studentEmail(String studentId) => '${studentId.trim().toLowerCase()}@batch.app';

class Db {
  static final _fs = FirebaseFirestore.instance;

  // ---- Batches ----
  static Stream<QuerySnapshot<Map<String, dynamic>>> batches() =>
      _fs.collection('batches').orderBy('name').snapshots();

  static Future<void> addBatch(String name, String subject) =>
      _fs.collection('batches').add({'name': name, 'subject': subject});

  static Future<void> deleteBatch(String id) => _fs.collection('batches').doc(id).delete();

  // ---- Students ----
  static Stream<QuerySnapshot<Map<String, dynamic>>> studentsOf(String batchId) =>
      _fs.collection('students').where('batchId', isEqualTo: batchId).snapshots();

  static Stream<DocumentSnapshot<Map<String, dynamic>>> student(String uid) =>
      _fs.collection('students').doc(uid).snapshots();

  /// Creates the student's login using a secondary Firebase app so the
  /// teacher stays signed in, then writes the Firestore records.
  static Future<void> createStudent(Student s, String password) async {
    final secondary = await Firebase.initializeApp(
      name: 'secondary',
      options: Firebase.app().options,
    );
    try {
      final auth = FirebaseAuth.instanceFor(app: secondary);
      final cred = await auth.createUserWithEmailAndPassword(
          email: studentEmail(s.studentId), password: password);
      final uid = cred.user!.uid;
      await auth.signOut();
      final batch = _fs.batch();
      batch.set(_fs.collection('users').doc(uid), {'role': 'student'});
      batch.set(_fs.collection('students').doc(uid), s.toMap());
      await batch.commit();
    } finally {
      await secondary.delete();
    }
  }

  static Future<void> updateStudent(Student s) =>
      _fs.collection('students').doc(s.uid).update(s.toMap()..remove('paidMonths'));

  /// Removes the student's data. (Delete the login itself in Firebase Console.)
  static Future<void> deleteStudent(String uid) async {
    await _fs.collection('students').doc(uid).delete();
    await _fs.collection('users').doc(uid).delete();
  }

  static Future<void> setPaid(String uid, String month, bool paid) =>
      _fs.collection('students').doc(uid).update({
        'paidMonths': paid ? FieldValue.arrayUnion([month]) : FieldValue.arrayRemove([month]),
      });
}

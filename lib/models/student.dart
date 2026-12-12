import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String uid, batchId, name, studentId, whatsapp, parentName, parentPhone;
  final List<String> paidMonths;

  Student({
    required this.uid,
    required this.batchId,
    required this.name,
    required this.studentId,
    required this.whatsapp,
    required this.parentName,
    required this.parentPhone,
    this.paidMonths = const [],
  });

  factory Student.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Student(
      uid: d.id,
      batchId: m['batchId'] ?? '',
      name: m['name'] ?? '',
      studentId: m['studentId'] ?? '',
      whatsapp: m['whatsapp'] ?? '',
      parentName: m['parentName'] ?? '',
      parentPhone: m['parentPhone'] ?? '',
      paidMonths: List<String>.from(m['paidMonths'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
        'batchId': batchId,
        'name': name,
        'studentId': studentId,
        'whatsapp': whatsapp,
        'parentName': parentName,
        'parentPhone': parentPhone,
        'paidMonths': paidMonths,
      };
}

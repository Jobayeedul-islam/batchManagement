import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/db.dart';

class StudentForm extends StatefulWidget {
  final String batchId;
  final Student? existing;
  const StudentForm({super.key, required this.batchId, this.existing});
  @override
  State<StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<StudentForm> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _sid = TextEditingController(text: widget.existing?.studentId);
  late final _wa = TextEditingController(text: widget.existing?.whatsapp);
  late final _pn = TextEditingController(text: widget.existing?.parentName);
  late final _pp = TextEditingController(text: widget.existing?.parentPhone);
  final _pw = TextEditingController();
  bool _busy = false;

  bool get _editing => widget.existing != null;

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final s = Student(
        uid: widget.existing?.uid ?? '',
        batchId: widget.batchId,
        name: _name.text.trim(),
        studentId: _sid.text.trim(),
        whatsapp: _wa.text.trim(),
        parentName: _pn.text.trim(),
        parentPhone: _pp.text.trim(),
        paidMonths: widget.existing?.paidMonths ?? [],
      );
      if (_editing) {
        await Db.updateStudent(s);
      } else {
        await Db.createStudent(s, _pw.text);
      }
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _snack(e.code == 'email-already-in-use' ? 'That student ID already exists' : (e.message ?? 'Error'));
    } catch (e) {
      _snack('Error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Widget _field(TextEditingController c, String label,
      {TextInputType? type, bool enabled = true, bool obscure = false, int minLen = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        enabled: enabled,
        obscureText: obscure,
        keyboardType: type,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (v) => (v == null || v.trim().length < minLen)
            ? (minLen > 1 ? 'At least $minLen characters' : 'Required')
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit student' : 'Add student')),
      body: Form(
        key: _key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          _field(_name, 'Student name'),
          _field(_sid, 'Student ID', enabled: !_editing),
          _field(_wa, 'WhatsApp number', type: TextInputType.phone),
          _field(_pn, "Parent's name"),
          _field(_pp, "Parent's phone", type: TextInputType.phone),
          if (!_editing) _field(_pw, 'Login password for student', obscure: true, minLen: 6),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save'),
          ),
        ]),
      ),
    );
  }
}

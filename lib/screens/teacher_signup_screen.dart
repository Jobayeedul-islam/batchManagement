import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TeacherSignupScreen extends StatefulWidget {
  const TeacherSignupScreen({super.key});
  @override
  State<TeacherSignupScreen> createState() => _TeacherSignupScreenState();
}

class _TeacherSignupScreenState extends State<TeacherSignupScreen> {
  final _key = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _signup() async {
    if (!_key.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    User? user;
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _email.text.trim(), password: _pw.text);
      user = cred.user!;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({'role': 'teacher', 'code': _code.text.trim()});
<<<<<<< HEAD
      if (mounted) Navigator.pop(context);
=======
      if (mounted) Navigator.pop(context); 
>>>>>>> bc610bba19fbe227a90a3e641dd6ecc42e6a898b
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? 'Sign up failed');
    } on FirebaseException {
      await user?.delete();
      setState(() => _error = 'Invalid teacher code.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teacher sign up')),
      body: Form(
        key: _key,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
                labelText: 'Email', border: OutlineInputBorder()),
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _pw,
            obscureText: true,
            decoration: const InputDecoration(
                labelText: 'Password (min 6)', border: OutlineInputBorder()),
            validator: (v) =>
                (v == null || v.length < 6) ? 'At least 6 characters' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _code,
            obscureText: true,
            decoration: const InputDecoration(
                labelText: 'Teacher code', border: OutlineInputBorder()),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          const SizedBox(height: 15),
          FilledButton(
            onPressed: _busy ? null : _signup,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Create teacher account'),
          ),
        ]),
      ),
    );
  }
}

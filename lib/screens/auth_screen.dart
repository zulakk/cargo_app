import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../domain/rules.dart';
import '../state/auth_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.register = false});
  final bool register;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthState>();
    setState(() => _busy = true);
    final error = widget.register
        ? await auth.register(_name.text.trim(), _phone.text, _password.text)
        : await auth.signIn(_phone.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reg = widget.register;
    return Scaffold(
      appBar: AppBar(title: Text(reg ? 'Бүртгүүлэх' : 'Нэвтрэх')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (reg)
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Нэр'),
                validator: (v) =>
                    v!.trim().isEmpty ? 'Нэрээ оруулна уу' : null,
              ),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Утас'),
              validator: (v) => validatePhone(v!),
            ),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Нууц үг'),
              validator: (v) => validatePassword(v!),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(reg ? 'Бүртгүүлэх' : 'Нэвтрэх'),
            ),
            TextButton(
              onPressed: () => context.go(reg ? '/login' : '/register'),
              child: Text(reg ? 'Нэвтрэх рүү буцах' : 'Шинээр бүртгүүлэх'),
            ),
          ],
        ),
      ),
    );
  }
}

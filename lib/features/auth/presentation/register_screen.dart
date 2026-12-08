import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/register_input.dart';
import 'register_providers.dart';

/// Layar registrasi pelanggan (L1b, E01, KF-01).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidePassword = true;

  /// Galat per kolom dari server (422), contoh: {'phone': '...'}.
  Map<String, String> _serverErrors = {};

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _clearServerErrors() {
    if (_serverErrors.isNotEmpty) setState(() => _serverErrors = {});
  }

  Future<void> _submit() async {
    _clearServerErrors();
    if (!_formKey.currentState!.validate()) return;

    final email = _email.text.trim();
    final input = RegisterInput(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: email.isEmpty ? null : email,
      password: _password.text,
    );

    final notifier = ref.read(registerProvider.notifier);
    await notifier.submit(input);
    if (!mounted) return;

    final error = ref.read(registerProvider).error;
    final messenger = ScaffoldMessenger.of(context);
    notifier.reset();

    if (error != null) {
      if (error is AppException) {
        setState(() => _serverErrors = error.fieldErrors);
      }
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
      return;
    }

    messenger.showSnackBar(
      const SnackBar(content: Text('Registrasi berhasil. Silakan masuk.')),
    );
    context.pop();
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );

  Widget _passwordToggle() => IconButton(
        icon: Icon(
          _hidePassword
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
        onPressed: () => setState(() => _hidePassword = !_hidePassword),
      );

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(registerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Text(
              'Buat akun untuk booking dan pantau servis kendaraan Anda.',
              style: TextStyle(color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 20),
            _label('Nama lengkap'),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Contoh: Budi Santoso',
                errorText: _serverErrors['name'],
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama wajib diisi'
                  : null,
            ),
            const SizedBox(height: 20),
            _label('Nomor HP'),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]')),
              ],
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Contoh: 081234567890',
                errorText: _serverErrors['phone'],
              ),
              validator: (v) {
                final text = (v ?? '').replaceAll(RegExp(r'[\s\-]'), '');
                if (text.isEmpty) return 'Nomor HP wajib diisi';
                if (!RegExp(r'^(\+62|62|0)8[0-9]{8,12}$').hasMatch(text)) {
                  return 'Nomor HP tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _label('Email (opsional)'),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Contoh: budi@contoh.com',
                errorText: _serverErrors['email'],
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return null;
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
                  return 'Email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _label('Password'),
            TextFormField(
              controller: _password,
              obscureText: _hidePassword,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Minimal 8 karakter',
                errorText: _serverErrors['password'],
                suffixIcon: _passwordToggle(),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password wajib diisi';
                if (v.length < 8) return 'Password minimal 8 karakter';
                return null;
              },
            ),
            const SizedBox(height: 20),
            _label('Ulangi password'),
            TextFormField(
              controller: _confirm,
              obscureText: _hidePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => saving ? null : _submit(),
              decoration: const InputDecoration(hintText: 'Ketik ulang password'),
              validator: (v) =>
                  v != _password.text ? 'Password tidak sama' : null,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: saving ? null : _submit,
            child: saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Daftar'),
          ),
        ),
      ),
    );
  }
}
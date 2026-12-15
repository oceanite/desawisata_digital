// UC-15 | WBS 3.3.1 — layar masuk (email + password).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import 'auth_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _memuat = false;
  bool _sembunyi = true;
  String? _galat;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      await ref.read(authServiceProvider).masuk(_email.text, _password.text);
      // router otomatis pindah ke beranda saat sesi & profil tersedia
    } on GalatMasuk catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.gelap,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(children: [
                const Icon(Icons.holiday_village_rounded, size: 88, color: Colors.white),
                const SizedBox(height: 12),
                const Text('DesaWisata Digital',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                const Text('Koperasi Desa Wisata',
                    style: TextStyle(fontSize: 16, color: Colors.white70)),
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _form,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                              labelText: 'Email', prefixIcon: Icon(Icons.email_rounded)),
                          validator: (v) =>
                              (v == null || !v.contains('@')) ? 'Masukkan email yang benar' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _password,
                          obscureText: _sembunyi,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) => _masuk(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_rounded),
                            suffixIcon: IconButton(
                              tooltip: _sembunyi ? 'Tampilkan' : 'Sembunyikan',
                              icon: Icon(_sembunyi
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded),
                              onPressed: () => setState(() => _sembunyi = !_sembunyi),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? 'Masukkan password' : null,
                        ),
                        if (_galat != null) ...[
                          const SizedBox(height: 16),
                          Text(_galat!,
                              style: const TextStyle(color: Warna.merah, fontSize: 16)),
                        ],
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: _memuat ? null : _masuk,
                          icon: _memuat
                              ? const SizedBox(
                                  width: 22, height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 3))
                              : const Icon(Icons.login_rounded),
                          label: Text(_memuat ? 'Memproses…' : 'Masuk'),
                        ),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Login pertama butuh internet. Setelah itu aplikasi tetap bisa dipakai tanpa sinyal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

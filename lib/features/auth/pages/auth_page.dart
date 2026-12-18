import 'package:flutter/material.dart';

import '../../../core/data/demo_store.dart';
import '../../../core/widgets/demo_ui.dart';
import '../../../core/widgets/sewaskill_logo.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  bool _register = false;
  bool _lihatPassword = false;
  bool _memuat = false;
  String _nama = '', _email = '', _password = '', _lokasi = '';
  String? _wajib(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Kolom ini wajib diisi';
    if (text.length < 2) return 'Minimal 2 karakter';
    return null;
  }

  Future<void> _masuk() async {
    if (_memuat || !_form.currentState!.validate()) return;
    setState(() => _memuat = true);
    await jalankanAksi(context, () async {
      if (_register) {
        await DemoStore.instance.register(_nama, _email, _password, _lokasi);
      } else {
        await DemoStore.instance.login(_email, _password);
      }
    });
    if (mounted) setState(() => _memuat = false);
  }

  Future<void> _masukDemo(String role) async {
    if (_memuat) return;
    setState(() => _memuat = true);
    await jalankanAksi(context, () => DemoStore.instance.loginDemo(role));
    if (mounted) setState(() => _memuat = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const Center(child: SewaSkillLogo()),
                const SizedBox(height: 16),
                const Text(
                  'SewaSkill',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Temukan teman ahli untuk ide berikutnya.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.cardInset),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _register ? 'Buat akun' : 'Masuk ke akunmu',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (_register) ...[
                            TextFormField(
                              key: const ValueKey('auth-nama'),
                              decoration: const InputDecoration(
                                labelText: 'Nama',
                              ),
                              onChanged: (v) => _nama = v,
                              validator: _wajib,
                            ),
                            const SizedBox(height: AppSpacing.fieldGap),
                            TextFormField(
                              key: const ValueKey('auth-lokasi'),
                              decoration: const InputDecoration(
                                labelText: 'Lokasi',
                              ),
                              onChanged: (v) => _lokasi = v,
                              validator: _wajib,
                            ),
                            const SizedBox(height: AppSpacing.fieldGap),
                          ],
                          TextFormField(
                            key: const ValueKey('auth-email'),
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                            ),
                            onChanged: (v) => _email = v,
                            validator: Validators.email,
                          ),
                          const SizedBox(height: AppSpacing.fieldGap),
                          TextFormField(
                            key: const ValueKey('auth-password'),
                            obscureText: !_lihatPassword,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              suffixIcon: IconButton(
                                tooltip: 'Lihat password',
                                icon: Icon(
                                  _lihatPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _lihatPassword = !_lihatPassword,
                                ),
                              ),
                            ),
                            onChanged: (v) => _password = v,
                            validator: Validators.password,
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _memuat ? null : _masuk,
                            child: _memuat
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(_register ? 'Daftar' : 'Masuk'),
                          ),
                          const SizedBox(height: AppSpacing.actionGap),
                          TextButton(
                            onPressed: () => setState(() {
                              _register = !_register;
                              _form.currentState?.reset();
                            }),
                            child: Text(
                              _register
                                  ? 'Sudah punya akun? Masuk'
                                  : 'Belum punya akun? Daftar',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Coba akun demo',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final akun in const [
                      ('pencari', 'Pembeli'),
                      ('penyedia', 'Penjual'),
                      ('admin', 'Admin'),
                    ])
                      OutlinedButton(
                        onPressed: _memuat ? null : () => _masukDemo(akun.$1),
                        child: Text('Demo ${akun.$2}'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Terhubung ke backend SewaSkill.\nPassword akun contoh: demo123',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

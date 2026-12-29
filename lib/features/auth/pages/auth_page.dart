import 'dart:async';

import '../../../core/widgets/province_picker.dart';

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

  @override
  void initState() {
    super.initState();
    DemoStore.instance.bangunkanServer();
  }

  Future<void> _masuk() async {
    if (_memuat || !validasiForm(_form)) return;
    setState(() => _memuat = true);
    await jalankanAksi(context, () async {
      if (_register) {
        await DemoStore.instance.register(_nama, _email, _password, _lokasi);
      } else {
        await DemoStore.instance.login(_email, _password);
      }
    }, indikator: false);
    if (mounted) setState(() => _memuat = false);
  }

  Future<void> _masukDemo(String role) async {
    if (_memuat) return;
    setState(() => _memuat = true);
    await jalankanAksi(
      context,
      () => DemoStore.instance.loginDemo(role),
      indikator: false,
    );
    if (mounted) setState(() => _memuat = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width < 300 ? 12 : 20,
              ),
              children: [
                const Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SewaSkillLogo(size: 32),

                    Text(
                      'SewaSkill',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                _kartuForm(),
                const SizedBox(height: 24),
                _demo(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuForm() {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _register ? 'Buat akun' : 'Masuk',
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Cari jasa atau kelola pesananmu.',
            style: TextStyle(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 24),
          if (_register) ...[
            TextFormField(
              key: const ValueKey('auth-nama'),
              decoration: const InputDecoration(labelText: 'Nama'),
              onChanged: (v) => _nama = v,
              validator: (v) => Validators.teks(v, 'Nama', min: 2, maks: 80),
            ),
            const SizedBox(height: AppSpacing.fieldGap),
            ProvinceField(
              key: const ValueKey('auth-lokasi'),
              onChanged: (v) => _lokasi = v,
            ),
            const SizedBox(height: AppSpacing.fieldGap),
          ],
          TextFormField(
            key: const ValueKey('auth-email'),
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            onChanged: (v) => _email = v,
            // An account from the web app can have an unusual address.
            validator: (v) => _register
                ? Validators.email(v)
                : Validators.teks(v, 'Email', maks: 120),
          ),
          const SizedBox(height: AppSpacing.fieldGap),
          TextFormField(
            key: const ValueKey('auth-password'),
            obscureText: !_lihatPassword,
            decoration: InputDecoration(
              labelText: 'Kata sandi',
              suffixIcon: IconButton(
                tooltip: _lihatPassword
                    ? 'Sembunyikan kata sandi'
                    : 'Lihat kata sandi',
                icon: Icon(
                  _lihatPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () =>
                    setState(() => _lihatPassword = !_lihatPassword),
              ),
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _masuk(),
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
          if (_memuat) const _InfoServer(),
          const SizedBox(height: AppSpacing.actionGap),
          TextButton(
            onPressed: () => setState(() {
              _register = !_register;
              _lihatPassword = false;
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
    );
  }

  Widget _demo() {
    const roles = [
      ('pencari', 'Pembeli', Icons.person_outline_rounded),
      ('penyedia', 'Penjual', Icons.storefront_outlined),
      ('admin', 'Admin', Icons.shield_outlined),
    ];
    return Column(
      children: [
        const Row(
          children: [
            Expanded(child: Divider(color: AppColors.track)),
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  'Coba akun demo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.inkSoft,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Expanded(child: Divider(color: AppColors.track)),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, bounds) {
            final stacked =
                bounds.maxWidth < MediaQuery.textScalerOf(context).scale(240);
            final width = stacked
                ? bounds.maxWidth
                : (bounds.maxWidth - 20) / 3;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (role, label, icon) in roles)
                  SizedBox(
                    width: width,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        foregroundColor: const Color(0xFF07166E),
                        backgroundColor: const Color(0xFFE1EBFF),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 4,
                        ),
                      ),
                      onPressed: _memuat ? null : () => _masukDemo(role),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 26, color: const Color(0xFF102ED2)),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Explains a long first request, because a sleeping server starts slowly.
class _InfoServer extends StatefulWidget {
  const _InfoServer();
  @override
  State<_InfoServer> createState() => _InfoServerState();
}

class _InfoServerState extends State<_InfoServer> {
  late final Timer _waktu;
  bool _tampil = false;

  @override
  void initState() {
    super.initState();
    _waktu = Timer(const Duration(seconds: 5), () {
      setState(() => _tampil = true);
    });
  }

  @override
  void dispose() {
    _waktu.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _tampil
      ? const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Server sedang disiapkan. Ini bisa memakan waktu sampai satu menit.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.inkSoft, height: 1.4),
          ),
        )
      : const SizedBox.shrink();
}

import 'package:flutter/material.dart';

import '../../../core/models/pengguna.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/sewaskill_logo.dart';
import '../../../core/widgets/ui_kit.dart';

class ProfileHeader extends StatelessWidget {
  final Pengguna user;
  final VoidCallback? onEdit;
  const ProfileHeader({super.key, required this.user, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final title = switch (user.role) {
      'admin' => 'Profil admin',
      'penyedia' => 'Profil penjual',
      _ => 'Profil pembeli',
    };
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 42),
              child: _cover(title),
            ),
            Material(
              color: AppColors.background,
              shape: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: _avatar(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              Text(
                user.nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.inkSoft, fontSize: 14),
              ),
              if (user.role == 'admin' || user.lokasi.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  user.role == 'admin' ? 'Administrator' : user.lokasi,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
              if (user.role == 'penyedia')
                for (final item in [user.keahlian, user.pengalaman])
                  if (item.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(item, textAlign: TextAlign.center),
                    ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _avatar() {
    if (user.role == 'admin') {
      return const CircleAvatar(
        radius: 39,
        backgroundColor: AppColors.primary,
        child: Icon(
          Icons.admin_panel_settings_outlined,
          color: Colors.white,
          size: 38,
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Edit profil',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onEdit,
        child: InitialAvatar(
          nama: user.nama,
          radius: 39,
          background: Color(user.warnaAvatar),
          foreground: Colors.white,
        ),
      ),
    );
  }

  Widget _cover(String title) => ColoredBox(
    color: AppColors.ink,
    child: Stack(
      children: [
        const Positioned(left: -56, bottom: -96, child: _BrandMark(size: 194)),
        const Positioned(right: -28, bottom: -53, child: _BrandMark(size: 128)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 54),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (onEdit != null)
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Edit profil',
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                )
              else
                const SizedBox(height: 48),
            ],
          ),
        ),
      ],
    ),
  );
}

class _BrandMark extends StatelessWidget {
  final double size;
  const _BrandMark({required this.size});
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0x455D83FF), BlendMode.srcIn),
        child: SewaSkillLogo(size: size),
      ),
    ),
  );
}

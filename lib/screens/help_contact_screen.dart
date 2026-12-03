import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

class HelpContactScreen extends StatelessWidget {
  const HelpContactScreen({super.key});

  Future<void> _launchAction(
    BuildContext context, {
    required Uri uri,
    required String fallbackMessage,
  }) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMessage)),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(fallbackMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kontak Bantuan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Banner Empatik
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF0F9FF), Color(0xFFE0F2FE)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.primaryLight.withValues(alpha: 0.4),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Kamu Tidak Harus Sendirian',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Meminta bantuan profesional adalah langkah yang berani dan bijak. Jika beban terasa terlalu berat, hubungi layanan konseling di bawah ini.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.55,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Layanan Konseling Kampus',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          _ContactCard(
            icon: Icons.school_rounded,
            accentColor: AppColors.primary,
            softColor: AppColors.primarySoft,
            title: 'Unit Bimbingan & Konseling Kampus',
            subtitle:
                'Layanan konseling gratis dan rahasia untuk seluruh mahasiswa aktif (Senin–Jumat, 08.00–16.00 WIB).',
            badge: 'Gratis Mahasiswa',
            buttonLabel: 'Hubungi via WhatsApp',
            buttonIcon: Icons.chat_bubble_outline_rounded,
            onPressed: () => _launchAction(
              context,
              uri: Uri.parse(
                'https://wa.me/6281200000000?text=Halo%20Unit%20Konseling%20Kampus%2C%20saya%20ingin%20menjadwalkan%20sesi%20konseling.',
              ),
              fallbackMessage:
                  'Tidak dapat membuka WhatsApp. Silakan hubungi Unit BK kampusmu secara langsung.',
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Hotline Darurat Kesehatan Mental',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          _ContactCard(
            icon: Icons.phone_in_talk_rounded,
            accentColor: const Color(0xFFF43F5E),
            softColor: const Color(0xFFFFF1F2),
            title: 'Layanan Kesehatan Jiwa Kemenkes (119)',
            subtitle:
                'Layanan konseling psikologis dan krisis kesehatan mental nasional (Telepon 119 ext. 8).',
            badge: 'Prioritas',
            buttonLabel: 'Telepon 119',
            buttonIcon: Icons.call_rounded,
            isUrgent: true,
            onPressed: () => _launchAction(
              context,
              uri: Uri(scheme: 'tel', path: '119'),
              fallbackMessage:
                  'Perangkat tidak mendukung panggilan langsung. Hubungi 119 ext. 8 dari ponselmu.',
            ),
          ),
          const SizedBox(height: 12),

          _ContactCard(
            icon: Icons.emergency_rounded,
            accentColor: const Color(0xFFF59E0B),
            softColor: const Color(0xFFFFFBEB),
            title: 'Nomor Darurat Nasional (112)',
            subtitle:
                'Akses cepat bebas pulsa 24 jam untuk kondisi darurat medis atau keselamatan segera.',
            badge: '24 Jam',
            buttonLabel: 'Telepon 112',
            buttonIcon: Icons.call_rounded,
            onPressed: () => _launchAction(
              context,
              uri: Uri(scheme: 'tel', path: '112'),
              fallbackMessage:
                  'Perangkat tidak mendukung panggilan langsung. Hubungi 112 dari ponselmu.',
            ),
          ),
          const SizedBox(height: 12),

          _ContactCard(
            icon: Icons.public_rounded,
            accentColor: const Color(0xFF10B981),
            softColor: const Color(0xFFECFDF5),
            title: 'Into The Light Indonesia',
            subtitle:
                'Panduan edukasi kesehatan mental dan daftar layanan konseling terpercaya di Indonesia.',
            badge: 'Edukasi & Direktori',
            buttonLabel: 'Kunjungi Situs',
            buttonIcon: Icons.open_in_new_rounded,
            onPressed: () => _launchAction(
              context,
              uri: Uri.parse('https://www.intothelightid.org/tentang-bunuh-diri/layanan-konseling/'),
              fallbackMessage:
                  'Buka browser dan kunjungi intothelightid.org untuk daftar layanan konseling.',
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final Color softColor;
  final String title;
  final String subtitle;
  final String badge;
  final String buttonLabel;
  final IconData buttonIcon;
  final VoidCallback onPressed;
  final bool isUrgent;

  const _ContactCard({
    required this.icon,
    required this.accentColor,
    required this.softColor,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.onPressed,
    this.isUrgent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUrgent
              ? accentColor.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: softColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: softColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: isUrgent ? accentColor : AppColors.primary,
              ),
              icon: Icon(buttonIcon, size: 18),
              label: Text(buttonLabel),
            ),
          ),
        ],
      ),
    );
  }
}

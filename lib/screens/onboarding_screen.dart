import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import 'main_navigation_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  int _currentPage = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icon: Icons.wb_sunny_outlined,
      title: 'Hai, Selamat Datang di RuangRasa',
      description:
          'Tempat sederhana dan tenang bagi mahasiswa untuk mengenali emosi, melepas penat kuliah, dan merawat kesehatan mental setiap hari.',
      accentBg: Color(0xFFE0F2FE),
      accentIcon: Color(0xFF0EA5E9),
    ),
    _OnboardingSlide(
      icon: Icons.edit_note_rounded,
      title: 'Catat Mood & Curhatanmu',
      description:
          'Rekam suasana hati dalam hitungan detik, tulis jurnal harian tanpa takut dihakimi, dan kenali pemicu stres seperti tugas atau organisasi.',
      accentBg: Color(0xFFECFDF5),
      accentIcon: Color(0xFF10B981),
    ),
    _OnboardingSlide(
      icon: Icons.self_improvement_rounded,
      title: 'Tarik Napas, Kamu Tidak Sendirian',
      description:
          'Latih pernapasan saat cemas, baca tips mengatasi burnout, dan akses kontak konseling kapan pun kamu membutuhkan dukungan.',
      accentBg: Color(0xFFF5F3FF),
      accentIcon: Color(0xFF8B5CF6),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await LocalStorageService.instance.completeOnboarding(
      name: _nameController.text,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
    );
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finishOnboarding,
                  child: const Text(
                    'Lewati',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: slide.accentBg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                slide.icon,
                                size: 56,
                                color: slide.accentIcon,
                              ),
                            ),
                            const SizedBox(height: 36),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.4,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.6,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (index == _slides.length - 1) ...[
                              const SizedBox(height: 32),
                              TextField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Nama panggilanmu (opsional)',
                                  hintText: 'Misal: Raka, Nisa, Budi...',
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  child: Text(isLastPage ? 'Mulai Sekarang' : 'Lanjut'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final IconData icon;
  final String title;
  final String description;
  final Color accentBg;
  final Color accentIcon;

  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
    required this.accentBg,
    required this.accentIcon,
  });
}

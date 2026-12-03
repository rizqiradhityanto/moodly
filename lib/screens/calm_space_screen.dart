import 'dart:async';
import 'package:flutter/material.dart';
import '../models/self_care_article.dart';
import '../theme/app_theme.dart';

enum _BreathPhase {
  idle,
  inhale,
  hold,
  exhale;

  String get title {
    switch (this) {
      case _BreathPhase.idle:
        return 'Siap Relaksasi?';
      case _BreathPhase.inhale:
        return 'Tarik Napas';
      case _BreathPhase.hold:
        return 'Tahan Napas';
      case _BreathPhase.exhale:
        return 'Hembuskan Perlahan';
    }
  }

  String get subtitle {
    switch (this) {
      case _BreathPhase.idle:
        return 'Pola tenang 4 - 4 - 6 detik';
      case _BreathPhase.inhale:
        return 'Hirup udara lembut melalui hidung';
      case _BreathPhase.hold:
        return 'Rasakan ketenangan di dadamu';
      case _BreathPhase.exhale:
        return 'Lepaskan ketegangan lewat mulut';
    }
  }

  int get durationSeconds {
    switch (this) {
      case _BreathPhase.idle:
        return 0;
      case _BreathPhase.inhale:
        return 4;
      case _BreathPhase.hold:
        return 4;
      case _BreathPhase.exhale:
        return 6;
    }
  }
}

class CalmSpaceScreen extends StatefulWidget {
  const CalmSpaceScreen({super.key});

  @override
  State<CalmSpaceScreen> createState() => _CalmSpaceScreenState();
}

class _CalmSpaceScreenState extends State<CalmSpaceScreen> {
  _BreathPhase _phase = _BreathPhase.idle;
  int _secondsLeft = 0;
  int _completedCycles = 0;
  Timer? _timer;

  bool get _isRunning => _phase != _BreathPhase.idle;

  void _toggleBreathing() {
    if (_isRunning) {
      _stopBreathing();
    } else {
      _startBreathing();
    }
  }

  void _startBreathing() {
    _completedCycles = 0;
    _setPhase(_BreathPhase.inhale);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        _advancePhase();
      }
    });
  }

  void _advancePhase() {
    switch (_phase) {
      case _BreathPhase.inhale:
        _setPhase(_BreathPhase.hold);
        break;
      case _BreathPhase.hold:
        _setPhase(_BreathPhase.exhale);
        break;
      case _BreathPhase.exhale:
        _completedCycles++;
        _setPhase(_BreathPhase.inhale);
        break;
      case _BreathPhase.idle:
        break;
    }
  }

  void _setPhase(_BreathPhase next) {
    setState(() {
      _phase = next;
      _secondsLeft = next.durationSeconds;
    });
  }

  void _stopBreathing() {
    _timer?.cancel();
    setState(() {
      _phase = _BreathPhase.idle;
      _secondsLeft = 0;
    });
  }

  double get _circleSize {
    switch (_phase) {
      case _BreathPhase.idle:
        return 126;
      case _BreathPhase.inhale:
        return 184;
      case _BreathPhase.hold:
        return 184;
      case _BreathPhase.exhale:
        return 118;
    }
  }

  Duration get _circleAnimDuration {
    switch (_phase) {
      case _BreathPhase.inhale:
        return const Duration(seconds: 4);
      case _BreathPhase.exhale:
        return const Duration(seconds: 6);
      case _BreathPhase.hold:
      case _BreathPhase.idle:
        return const Duration(milliseconds: 500);
    }
  }

  void _showArticleSheet(SelfCareArticle article) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, controller) {
            return ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: article.softColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        article.category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: article.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${article.readTimeMinutes} menit baca',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  article.summary,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Langkah Praktis',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...article.tips.asMap().entries.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: article.softColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${item.key + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: article.accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.value,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.55,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ruang Tenang'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Kartu Latihan Pernapasan Interaktif
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Latihan Pernapasan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (_completedCycles > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$_completedCycles siklus',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Animasi Lingkaran Pernapasan
                SizedBox(
                  height: 200,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedContainer(
                          duration: _circleAnimDuration,
                          curve: Curves.easeInOut,
                          width: _circleSize + 24,
                          height: _circleSize + 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryLight.withValues(alpha: 0.14),
                          ),
                        ),
                        AnimatedContainer(
                          duration: _circleAnimDuration,
                          curve: Curves.easeInOut,
                          width: _circleSize,
                          height: _circleSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primaryLight,
                                AppColors.primary,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.25),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isRunning) ...[
                                Text(
                                  '$_secondsLeft',
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const Text(
                                  'detik',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                              ] else
                                const Icon(
                                  Icons.air_rounded,
                                  size: 40,
                                  color: Colors.white,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  _phase.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _phase.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: _isRunning
                      ? OutlinedButton.icon(
                          onPressed: _toggleBreathing,
                          icon: const Icon(Icons.stop_rounded),
                          label: const Text('Hentikan Latihan'),
                        )
                      : ElevatedButton.icon(
                          onPressed: _toggleBreathing,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Mulai Tarik Napas'),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // Daftar Artikel Singkat / Tips Burnout
          const Text(
            'Bacaan Ringan & Tips Self-Care',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Panduan singkat untuk menjaga kesehatan mental di tengah padatnya kuliah.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),

          ...SelfCareArticle.sampleArticles.map((article) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => _showArticleSheet(article),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: article.softColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            article.icon,
                            color: article.accentColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    article.category,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: article.accentColor,
                                    ),
                                  ),
                                  const Text(
                                    ' • ',
                                    style: TextStyle(color: AppColors.textMuted),
                                  ),
                                  Text(
                                    '${article.readTimeMinutes} mnt',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                article.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                article.summary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

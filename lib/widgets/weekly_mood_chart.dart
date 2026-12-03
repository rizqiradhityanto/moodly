import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';

class WeeklyMoodChart extends StatelessWidget {
  final List<DailyMoodStat> stats;

  const WeeklyMoodChart({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final filledEntries = stats.where((s) => s.entry != null).toList();
    final double averageScore = filledEntries.isEmpty
        ? 0
        : filledEntries
                .map((s) => s.entry!.mood.score)
                .reduce((a, b) => a + b) /
            filledEntries.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Mood 7 Hari',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pantau ritme emosimu minggu ini',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  filledEntries.isEmpty
                      ? 'Belum ada data'
                      : 'Rata-rata ${averageScore.toStringAsFixed(1)}/5',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: stats.map((stat) {
                final entry = stat.entry;
                final double fraction =
                    entry == null ? 0.14 : (entry.mood.score / 5.0);
                final bool isToday = _isToday(stat.date);

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (entry != null)
                        Icon(
                          entry.mood.icon,
                          size: 16,
                          color: entry.mood.color,
                        )
                      else
                        const SizedBox(height: 16),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: fraction.clamp(0.14, 1.0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              width: 22,
                              decoration: BoxDecoration(
                                color: entry != null
                                    ? entry.mood.color.withValues(alpha: 0.85)
                                    : AppColors.border,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormatter.shortDay(stat.date),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}

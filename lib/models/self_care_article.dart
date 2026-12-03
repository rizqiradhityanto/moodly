import 'package:flutter/material.dart';

class SelfCareArticle {
  final String id;
  final String title;
  final String category;
  final int readTimeMinutes;
  final String summary;
  final List<String> tips;
  final IconData icon;
  final Color accentColor;
  final Color softColor;

  const SelfCareArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.readTimeMinutes,
    required this.summary,
    required this.tips,
    required this.icon,
    required this.accentColor,
    required this.softColor,
  });

  static const List<SelfCareArticle> sampleArticles = [
    SelfCareArticle(
      id: 'article-1',
      title: 'Mengenali Tanda Awal Burnout Kuliah',
      category: 'Burnout',
      readTimeMinutes: 3,
      summary:
          'Merasa lelah berkepanjangan meski sudah tidur cukup? Bisa jadi tubuh dan pikiranmu sedang memberi sinyal kelelahan akademik.',
      tips: [
        'Bedakan antara rasa malas sesaat dan kelelahan emosional yang menetap lebih dari 1 minggu.',
        'Pecah tugas besar menjadi target mikro berdurasi 15–20 menit agar otak tidak merasa kewalahan.',
        'Jadwalkan minimal 1 jam waktu bebas layar dan bebas tugas setiap hari tanpa rasa bersalah.',
        'Ceritakan kondisimu kepada teman dekat atau dosen wali sebelum tenggat menumpuk.',
      ],
      icon: Icons.battery_alert_rounded,
      accentColor: Color(0xFF0EA5E9),
      softColor: Color(0xFFF0F9FF),
    ),
    SelfCareArticle(
      id: 'article-2',
      title: 'Teknik Grounding 5-4-3-2-1 Saat Cemas',
      category: 'Kecemasan',
      readTimeMinutes: 2,
      summary:
          'Ketika pikiran terasa penuh menjelang presentasi atau ujian, teknik grounding membantu membawamu kembali ke saat ini.',
      tips: [
        '5 hal yang bisa kamu lihat di sekitarmu saat ini.',
        '4 hal yang bisa kamu sentuh dan rasakan teksturnya.',
        '3 suara yang bisa kamu dengar secara sadar.',
        '2 aroma yang bisa kamu cium di udara.',
        '1 hal yang kamu syukuri atau rasa yang bisa kamu kecap sekarang.',
      ],
      icon: Icons.spa_rounded,
      accentColor: Color(0xFF10B981),
      softColor: Color(0xFFECFDF5),
    ),
    SelfCareArticle(
      id: 'article-3',
      title: 'Belajar Bilang "Tidak" di Organisasi',
      category: 'Batasan Diri',
      readTimeMinutes: 3,
      summary:
          'Aktif berorganisasi itu baik, tetapi mengambil terlalu banyak kepanitiaan dapat menguras energi belajarmu.',
      tips: [
        'Tanyakan pada diri sendiri: apakah komitmen ini selaras dengan kapasitas waktuku semester ini?',
        'Gunakan kalimat sopan dan tegas: "Terima kasih atas kepercayaannya, tapi minggu ini aku sedang fokus menyelesaikan tugas akhir mata kuliah."',
        'Ingat bahwa menolak satu tugas berarti menjaga kualitas hasil pada tanggung jawabmu yang lain.',
      ],
      icon: Icons.shield_outlined,
      accentColor: Color(0xFF8B5CF6),
      softColor: Color(0xFFF5F3FF),
    ),
    SelfCareArticle(
      id: 'article-4',
      title: 'Reset Pola Tidur Setelah Begadang Deadline',
      category: 'Istirahat',
      readTimeMinutes: 2,
      summary:
          'Kurang tidur langsung memengaruhi regulasi emosi dan fokus di kelas. Ini cara ringan memulihkan ritme tidurmu.',
      tips: [
        'Hindari tidur siang lebih dari 30 menit agar rasa kantuk di malam hari tetap terjaga.',
        'Redupkan lampu kamar dan aktifkan mode malam di ponsel 45 menit sebelum tidur.',
        'Tulis daftar tugas besok di jurnal agar otak tidak terus memikirkannya di kasur.',
      ],
      icon: Icons.bedtime_outlined,
      accentColor: Color(0xFFF59E0B),
      softColor: Color(0xFFFFFBEB),
    ),
  ];
}

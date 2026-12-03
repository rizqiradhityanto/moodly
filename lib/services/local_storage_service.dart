import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/journal_entry.dart';
import '../models/mood_entry.dart';

/// Service penyimpanan lokal berbasis SharedPreferences + JSON.
/// Struktur method dan JSON dibuat rapi agar mudah dimigrasi ke REST API / MySQL.
class LocalStorageService extends ChangeNotifier {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  static const String _keyOnboardingDone = 'ruangrasa_onboarding_done';
  static const String _keyUserName = 'ruangrasa_user_name';
  static const String _keyMoodEntries = 'ruangrasa_mood_entries';
  static const String _keyJournalEntries = 'ruangrasa_journal_entries';
  static const String _keySeeded = 'ruangrasa_initial_seeded';

  SharedPreferences? _prefs;

  bool _hasSeenOnboarding = false;
  String _userName = 'Teman';
  List<MoodEntry> _moodEntries = [];
  List<JournalEntry> _journalEntries = [];

  bool get hasSeenOnboarding => _hasSeenOnboarding;
  String get userName => _userName;
  List<MoodEntry> get moodEntries => List.unmodifiable(_moodEntries);
  List<JournalEntry> get journalEntries => List.unmodifiable(_journalEntries);

  static const List<String> _affirmations = [
    'Kamu tidak harus menyelesaikan semuanya hari ini. Satu langkah kecil tetap berarti.',
    'Istirahat bukan tanda menyerah, melainkan cara merawat diri agar bisa melangkah lebih jauh.',
    'Nilai akademikmu tidak mendefinisikan seluruh nilai dirimu sebagai manusia.',
    'Tidak apa-apa merasa lelah. Beri dirimu izin untuk menarik napas sejenak.',
    'Setiap proses belajar butuh waktu. Kamu sedang bertumbuh, meski belum terlihat hari ini.',
    'Perasaanmu valid. Mengakui rasa cemas adalah langkah pertama menuju ketenangan.',
    'Kamu sudah melewati banyak hari berat sebelumnya, dan kamu mampu melewati hari ini juga.',
  ];

  String get dailyAffirmation {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return _affirmations[dayOfYear % _affirmations.length];
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = _prefs?.getBool(_keyOnboardingDone) ?? false;
    _userName = _prefs?.getString(_keyUserName) ?? 'Teman';

    final alreadySeeded = _prefs?.getBool(_keySeeded) ?? false;
    if (!alreadySeeded) {
      await _seedDummyData();
    } else {
      _loadFromPrefs();
    }
    notifyListeners();
  }

  void _loadFromPrefs() {
    final moodRaw = _prefs?.getString(_keyMoodEntries);
    if (moodRaw != null && moodRaw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(moodRaw) as List<dynamic>;
      _moodEntries = decoded
          .map((e) => MoodEntry.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final journalRaw = _prefs?.getString(_keyJournalEntries);
    if (journalRaw != null && journalRaw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(journalRaw) as List<dynamic>;
      _journalEntries = decoded
          .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
  }

  Future<void> _seedDummyData() async {
    final now = DateTime.now();

    _moodEntries = [
      MoodEntry(
        id: 'mood-seed-1',
        mood: MoodType.happy,
        createdAt: now.subtract(const Duration(days: 6, hours: 2)),
        note: 'Kuliah berjalan lancar dan sempat ngopi bareng teman.',
      ),
      MoodEntry(
        id: 'mood-seed-2',
        mood: MoodType.neutral,
        createdAt: now.subtract(const Duration(days: 5, hours: 1)),
        note: 'Hari biasa, mulai nyicil laporan praktikum.',
      ),
      MoodEntry(
        id: 'mood-seed-3',
        mood: MoodType.anxious,
        createdAt: now.subtract(const Duration(days: 4, hours: 3)),
        note: 'Agak tegang menjelang kuis Pemrograman Mobile.',
      ),
      MoodEntry(
        id: 'mood-seed-4',
        mood: MoodType.stressed,
        createdAt: now.subtract(const Duration(days: 3, hours: 2)),
        note: 'Tenggat tugas kelompok dan rapat himpunan berbarengan.',
      ),
      MoodEntry(
        id: 'mood-seed-5',
        mood: MoodType.happy,
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        note: 'Presentasi selesai dengan baik, lega banget!',
      ),
      MoodEntry(
        id: 'mood-seed-6',
        mood: MoodType.veryHappy,
        createdAt: now.subtract(const Duration(days: 1, hours: 5)),
        note: 'Tidur cukup 8 jam dan jalan sore keliling kampus.',
      ),
    ];

    _journalEntries = [
      JournalEntry(
        id: 'journal-seed-1',
        title: 'Akhirnya Presentasi Proyek Selesai',
        content:
            'Sempat deg-degan semalaman karena takut demo aplikasi error di depan dosen. Ternyata semua berjalan mulus dan kelompok kami dapat masukan yang membangun. Malam ini mau istirahat lebih awal tanpa buka laptop dulu.',
        mood: MoodType.veryHappy,
        triggers: const ['Tugas Kuliah', 'Istirahat'],
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      JournalEntry(
        id: 'journal-seed-2',
        title: 'Kepala Penuh Karena Jadwal Bentrok',
        content:
            'Hari ini rasanya capek banget. Rapat kepanitiaan mundur hampir dua jam, padahal masih harus menyelesaikan laporan praktikum. Aku sadar harus mulai belajar membagi prioritas dan berani bilang kalau sedang padat.',
        mood: MoodType.stressed,
        triggers: const ['Organisasi', 'Tugas Kuliah'],
        createdAt: now.subtract(const Duration(days: 3, hours: 1)),
        updatedAt: now.subtract(const Duration(days: 3, hours: 1)),
      ),
      JournalEntry(
        id: 'journal-seed-3',
        title: 'Mengatur Ulang Pengeluaran Bulan Ini',
        content:
            'Sempat cemas melihat saldo akhir bulan menipis karena banyak biaya cetak tugas dan jajan kopi saat begadang. Mulai minggu depan aku mau coba bawa botol minum sendiri dan masak sederhana di kos.',
        mood: MoodType.anxious,
        triggers: const ['Keuangan', 'Istirahat'],
        createdAt: now.subtract(const Duration(days: 4, hours: 6)),
        updatedAt: now.subtract(const Duration(days: 4, hours: 6)),
      ),
      JournalEntry(
        id: 'journal-seed-4',
        title: 'Ngobrol Hangat Bareng Sahabat',
        content:
            'Ternyata cerita singkat setelah kelas selesai bisa bikin hati jauh lebih ringan. Rasanya menyenangkan punya teman yang mau mendengarkan tanpa menghakimi.',
        mood: MoodType.happy,
        triggers: const ['Hubungan'],
        createdAt: now.subtract(const Duration(days: 6, hours: 2)),
        updatedAt: now.subtract(const Duration(days: 6, hours: 2)),
      ),
    ];

    await _persistMoods();
    await _persistJournals();
    await _prefs?.setBool(_keySeeded, true);
  }

  Future<void> _persistMoods() async {
    final encoded = jsonEncode(_moodEntries.map((e) => e.toJson()).toList());
    await _prefs?.setString(_keyMoodEntries, encoded);
  }

  Future<void> _persistJournals() async {
    final encoded = jsonEncode(_journalEntries.map((e) => e.toJson()).toList());
    await _prefs?.setString(_keyJournalEntries, encoded);
  }

  Future<void> completeOnboarding({String? name}) async {
    _hasSeenOnboarding = true;
    await _prefs?.setBool(_keyOnboardingDone, true);
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
      await _prefs?.setString(_keyUserName, _userName);
    }
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    if (name.trim().isEmpty) return;
    _userName = name.trim();
    await _prefs?.setString(_keyUserName, _userName);
    notifyListeners();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  MoodEntry? get todayMood {
    final now = DateTime.now();
    for (final entry in _moodEntries) {
      if (_isSameDay(entry.createdAt, now)) {
        return entry;
      }
    }
    return null;
  }

  Future<void> saveMoodCheckIn(MoodType mood, {String? note}) async {
    final now = DateTime.now();
    final existingIndex = _moodEntries.indexWhere(
      (e) => _isSameDay(e.createdAt, now),
    );

    if (existingIndex != -1) {
      _moodEntries[existingIndex] = _moodEntries[existingIndex].copyWith(
        mood: mood,
        createdAt: now,
        note: note,
      );
    } else {
      _moodEntries.insert(
        0,
        MoodEntry(
          id: 'mood-${now.millisecondsSinceEpoch}',
          mood: mood,
          createdAt: now,
          note: note,
        ),
      );
    }

    _moodEntries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _persistMoods();
    notifyListeners();
  }

  /// Mengembalikan daftar 7 hari terakhir (dari 6 hari lalu hingga hari ini).
  List<DailyMoodStat> getLast7DaysMoods() {
    final today = DateTime.now();
    final List<DailyMoodStat> stats = [];

    for (int i = 6; i >= 0; i--) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: i));
      MoodEntry? found;
      for (final entry in _moodEntries) {
        if (_isSameDay(entry.createdAt, day)) {
          found = entry;
          break;
        }
      }
      stats.add(DailyMoodStat(date: day, entry: found));
    }
    return stats;
  }

  Future<void> addJournal({
    required String title,
    required String content,
    required MoodType mood,
    required List<String> triggers,
  }) async {
    final now = DateTime.now();
    final entry = JournalEntry(
      id: 'journal-${now.millisecondsSinceEpoch}',
      title: title.trim(),
      content: content.trim(),
      mood: mood,
      triggers: triggers,
      createdAt: now,
      updatedAt: now,
    );
    _journalEntries.insert(0, entry);
    await _persistJournals();
    notifyListeners();
  }

  Future<void> updateJournal(JournalEntry updated) async {
    final idx = _journalEntries.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    _journalEntries[idx] = updated.copyWith(updatedAt: DateTime.now());
    await _persistJournals();
    notifyListeners();
  }

  Future<void> deleteJournal(String id) async {
    _journalEntries.removeWhere((e) => e.id == id);
    await _persistJournals();
    notifyListeners();
  }
}

class DailyMoodStat {
  final DateTime date;
  final MoodEntry? entry;

  const DailyMoodStat({
    required this.date,
    required this.entry,
  });
}

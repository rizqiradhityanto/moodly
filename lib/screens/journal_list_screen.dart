import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../models/mood_entry.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/journal_card.dart';
import 'journal_editor_screen.dart';

class JournalListScreen extends StatefulWidget {
  const JournalListScreen({super.key});

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  MoodType? _selectedFilter;

  Future<void> _openEditor([JournalEntry? entry]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => JournalEditorScreen(existingEntry: entry),
      ),
    );
  }

  Future<void> _confirmDelete(JournalEntry entry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Jurnal?',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Catatan "${entry.title}" akan dihapus secara permanen dari perangkat ini.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.moodStressed,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.instance.deleteJournal(entry.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan jurnal berhasil dihapus.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;

    return AnimatedBuilder(
      animation: storage,
      builder: (context, _) {
        final allEntries = storage.journalEntries;
        final filteredEntries = _selectedFilter == null
            ? allEntries
            : allEntries.where((e) => e.mood == _selectedFilter).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Jurnal Harian'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 2,
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Tulis Jurnal',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          body: Column(
            children: [
              // Filter Mood Chips
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _FilterPill(
                      label: 'Semua (${allEntries.length})',
                      selected: _selectedFilter == null,
                      onTap: () => setState(() => _selectedFilter = null),
                    ),
                    ...MoodType.values.map((mood) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _FilterPill(
                          label: '${mood.emoji} ${mood.label}',
                          selected: _selectedFilter == mood,
                          activeColor: mood.color,
                          activeBg: mood.softColor,
                          onTap: () => setState(() => _selectedFilter = mood),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Daftar Catatan Jurnal
              Expanded(
                child: filteredEntries.isEmpty
                    ? _EmptyJournalState(
                        isFiltered: _selectedFilter != null,
                        onWriteTap: () => _openEditor(),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                        itemCount: filteredEntries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final entry = filteredEntries[index];
                          return JournalCard(
                            entry: entry,
                            onTap: () => _openEditor(entry),
                            onDelete: () => _confirmDelete(entry),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color activeColor;
  final Color activeBg;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.activeColor = AppColors.primary,
    this.activeBg = AppColors.primarySoft,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeBg : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? activeColor : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _EmptyJournalState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onWriteTap;

  const _EmptyJournalState({
    required this.isFiltered,
    required this.onWriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 36,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isFiltered
                  ? 'Belum ada jurnal dengan mood ini'
                  : 'Jurnal harianmu masih kosong',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isFiltered
                  ? 'Coba pilih filter lain atau tulis catatan baru.'
                  : 'Mulai tulis cerita singkat tentang harimu hari ini.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (!isFiltered) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: onWriteTap,
                child: const Text('Mulai Menulis'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

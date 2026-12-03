import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../models/mood_entry.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mood_selector.dart';

class JournalEditorScreen extends StatefulWidget {
  final JournalEntry? existingEntry;

  const JournalEditorScreen({
    super.key,
    this.existingEntry,
  });

  @override
  State<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<JournalEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late MoodType _selectedMood;
  late Set<String> _selectedTriggers;
  bool _isSaving = false;

  bool get _isEditing => widget.existingEntry != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEntry;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _contentController = TextEditingController(text: existing?.content ?? '');
    _selectedMood = existing?.mood ?? MoodType.neutral;
    _selectedTriggers = Set<String>.from(existing?.triggers ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final storage = LocalStorageService.instance;
    if (_isEditing) {
      await storage.updateJournal(
        widget.existingEntry!.copyWith(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          mood: _selectedMood,
          triggers: _selectedTriggers.toList(),
        ),
      );
    } else {
      await storage.addJournal(
        title: _titleController.text,
        content: _contentController.text,
        mood: _selectedMood,
        triggers: _selectedTriggers.toList(),
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Perubahan jurnal berhasil disimpan.'
              : 'Jurnal barumu berhasil disimpan.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Jurnal' : 'Tulis Jurnal Baru'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _isSaving ? null : _save,
              child: const Text(
                'Simpan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Pilih Mood saat menulis
            const Text(
              'Mood saat menulis',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: MoodSelector(
                selectedMood: _selectedMood,
                compact: true,
                onSelected: (mood) => setState(() => _selectedMood = mood),
              ),
            ),
            const SizedBox(height: 20),

            // Judul Jurnal
            const Text(
              'Judul Catatan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Misal: Lega setelah presentasi kelompok',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul catatan tidak boleh kosong.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Tag Pemicu
            const Text(
              'Apa yang memengaruhi harimu? (Opsional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: JournalTriggers.all.map((tag) {
                final isSelected = _selectedTriggers.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: AppColors.primarySoft,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTriggers.add(tag);
                      } else {
                        _selectedTriggers.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Isi Curhatan
            const Text(
              'Ceritakan isi pikiranmu',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _contentController,
              maxLines: 8,
              minLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText:
                    'Tulis apa pun yang kamu rasakan hari ini. Ruang ini aman dan hanya tersimpan di perangkatmu...',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Isi curhatan tidak boleh kosong.';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: Text(
                  _isEditing ? 'Simpan Perubahan' : 'Simpan Jurnal',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

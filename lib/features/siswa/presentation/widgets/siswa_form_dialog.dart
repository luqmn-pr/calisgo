import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/siswa_model.dart';

/// Data hasil pengisian form Create / Update profil siswa.
class SiswaFormResult {
  final String nama;
  final String avatar;
  final int colorValue;

  const SiswaFormResult({
    required this.nama,
    required this.avatar,
    required this.colorValue,
  });
}

/// Dialog form bersama untuk menambah (Create) atau mengubah (Update) profil murid.
class SiswaFormDialog extends StatefulWidget {
  final SiswaModel? initialSiswa;
  final Future<void> Function(SiswaFormResult result) onSubmit;

  const SiswaFormDialog({
    super.key,
    this.initialSiswa,
    required this.onSubmit,
  });

  /// Tampilkan dialog Create murid baru.
  static Future<void> showCreate(
    BuildContext context, {
    required Future<void> Function(SiswaFormResult result) onSubmit,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => SiswaFormDialog(onSubmit: onSubmit),
    );
  }

  /// Tampilkan dialog Edit murid yang sudah ada.
  static Future<void> showEdit(
    BuildContext context, {
    required SiswaModel siswa,
    required Future<void> Function(SiswaFormResult result) onSubmit,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => SiswaFormDialog(
        initialSiswa: siswa,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<SiswaFormDialog> createState() => _SiswaFormDialogState();
}

class _SiswaFormDialogState extends State<SiswaFormDialog> {
  late final TextEditingController _nameCtrl;
  late String _selectedAvatar;
  late int _selectedColor;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.initialSiswa != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSiswa;
    _nameCtrl = TextEditingController(text: initial?.nama ?? '');
    _selectedAvatar = initial?.avatar ?? SiswaModel.availableAvatars.first;
    _selectedColor = initial?.colorValue ?? SiswaModel.availableColors.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final trimmed = _nameCtrl.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorText = 'Nama murid tidak boleh kosong');
      return;
    }
    if (_isSaving) return;

    setState(() {
      _errorText = null;
      _isSaving = true;
    });

    await widget.onSubmit(
      SiswaFormResult(
        nama: trimmed,
        avatar: _selectedAvatar,
        colorValue: _selectedColor,
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildNameAndColorSection(Color activeColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: TextField(
            controller: _nameCtrl,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) => _handleSave(),
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              labelText: 'Nama Lengkap Murid',
              hintText: 'Contoh: Aisyah Putri',
              errorText: _errorText,
              isDense: true,
              prefixIcon: Icon(Icons.badge_rounded, color: activeColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Pilih Warna Kartu:',
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w900,
            fontSize: 12,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: SiswaModel.availableColors.map((colorVal) {
            final selected = colorVal == _selectedColor;
            final swatch = Color(colorVal);
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = colorVal),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.black87 : Colors.white,
                    width: selected ? 2.5 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: swatch.withValues(alpha: 0.35),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAvatarSection(Color activeColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Avatar:',
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w900,
            fontSize: 12,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: SiswaModel.availableAvatars.map((emoji) {
            final selected = emoji == _selectedAvatar;
            return InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: () => setState(() => _selectedAvatar = emoji),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: selected
                      ? activeColor.withValues(alpha: 0.22)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: selected ? activeColor : Colors.grey.shade300,
                    width: selected ? 2.2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 19)),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = Color(_selectedColor);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final useTwoColumns = screenWidth >= 560;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      titlePadding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
      contentPadding: const EdgeInsets.fromLTRB(18, 2, 18, 6),
      actionsPadding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: activeColor.withValues(alpha: 0.18),
              border: Border.all(color: activeColor, width: 2),
            ),
            child: Center(
              child: Text(
                _selectedAvatar,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isEditing ? 'Edit Profil Murid' : 'Tambah Murid Baru',
              style: GoogleFonts.fredoka(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: useTwoColumns ? 560 : 420),
        child: SingleChildScrollView(
          child: useTwoColumns
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _buildNameAndColorSection(activeColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 5,
                      child: _buildAvatarSection(activeColor),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNameAndColorSection(activeColor),
                    const SizedBox(height: 12),
                    _buildAvatarSection(activeColor),
                  ],
                ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: Text(
            'Batal',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
          ),
        ),
        ElevatedButton.icon(
          onPressed: _isSaving ? null : _handleSave,
          icon: Icon(
            _isEditing ? Icons.save_rounded : Icons.person_add_rounded,
            size: 18,
          ),
          label: Text(
            _isEditing ? 'Simpan' : 'Tambah',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w900),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

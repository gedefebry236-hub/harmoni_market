import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:harmoni_market/models/profile_model.dart';
import 'package:harmoni_market/providers/profile_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  final ProfileModel profile;

  const EditProfileScreen({
    super.key,
    required this.profile,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _lightTeal = Color(0xFFE6F4F1);
  static const Color _backgroundGray = Color(0xFFF8FAFB);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _borderGray = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _errorRed = Color(0xFFDC2626);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _majorController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _bioController;

  Uint8List? _selectedImageBytes;
  String _selectedImageExtension = 'jpg';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _majorController = TextEditingController(text: widget.profile.major ?? '');
    _whatsappController =
        TextEditingController(text: widget.profile.whatsappNumber ?? '');
    _bioController = TextEditingController(text: widget.profile.bio ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _majorController.dispose();
    _whatsappController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatarFromGallery() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final nameParts = picked.name.split('.');
      final ext = nameParts.length > 1 ? nameParts.last.toLowerCase() : 'jpg';

      if (!mounted) return;
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageExtension = ext == 'png' ? 'png' : 'jpg';
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih foto dari galeri.'),
          backgroundColor: _errorRed,
        ),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProfileProvider>();
    final success = await provider.updateProfile(
      fullName: _nameController.text,
      major: _majorController.text,
      whatsappNumber: _whatsappController.text,
      bio: _bioController.text,
      avatarBytes: _selectedImageBytes,
      avatarExtension: _selectedImageExtension,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui.'),
          backgroundColor: _primaryTeal,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Gagal menyimpan perubahan profil.',
          ),
          backgroundColor: _errorRed,
        ),
      );
    }
  }

  String? _validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    if (trimmed.length < 2) {
      return 'Nama lengkap minimal 2 karakter';
    }
    return null;
  }

  String? _validateWhatsapp(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final regex = RegExp(r'^08[0-9]{8,11}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Nomor WhatsApp harus diawali 08 dan terdiri dari 10–13 digit';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, _) {
        final isSaving = provider.isSaving;

        return Scaffold(
          backgroundColor: _backgroundGray,
          appBar: AppBar(
            backgroundColor: _surfaceWhite,
            elevation: 0,
            scrolledUnderElevation: 0,
            automaticallyImplyLeading: false,
            titleSpacing: 8,
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, thickness: 1, color: _borderGray),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(foregroundColor: _textSecondary),
                  child: const Text(
                    'Batal',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
                const Text(
                  'Edit profil',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: isSaving ? null : _saveProfile,
                  style: TextButton.styleFrom(foregroundColor: _primaryTeal),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _primaryTeal,
                          ),
                        )
                      : const Text(
                          'Simpan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Column(
                      children: [
                        _buildAvatarPreview(),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: isSaving ? null : _pickAvatarFromGallery,
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 18,
                            color: _primaryTeal,
                          ),
                          label: const Text(
                            'Ganti foto',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _primaryTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Nama lengkap'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    enabled: !isSaving,
                    validator: _validateFullName,
                    decoration: _inputDecoration('Masukkan nama lengkap'),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Jurusan / Program Studi'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _majorController,
                    enabled: !isSaving,
                    decoration: _inputDecoration('Contoh: Teknik Informatika'),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Nomor WhatsApp (opsional)'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _whatsappController,
                    enabled: !isSaving,
                    keyboardType: TextInputType.phone,
                    validator: _validateWhatsapp,
                    decoration: _inputDecoration('081234567890'),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Bio singkat'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _bioController,
                    enabled: !isSaving,
                    maxLines: 3,
                    maxLength: 160,
                    decoration: _inputDecoration(
                      'Ceritakan sedikit tentang barang yang sering dijual atau lokasi COD...',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatarPreview() {
    if (_selectedImageBytes != null) {
      return CircleAvatar(
        radius: 44,
        backgroundColor: _lightTeal,
        backgroundImage: MemoryImage(_selectedImageBytes!),
      );
    }

    final avatarUrl = widget.profile.avatarUrl;
    if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      return CircleAvatar(
        radius: 44,
        backgroundColor: _lightTeal,
        backgroundImage: NetworkImage(avatarUrl),
      );
    }

    return CircleAvatar(
      radius: 44,
      backgroundColor: _lightTeal,
      child: Text(
        widget.profile.initial,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: _primaryTeal,
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: _textPrimary,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: _textSecondary),
      filled: true,
      fillColor: _surfaceWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _borderGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _primaryTeal, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _errorRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _errorRed, width: 1.4),
      ),
    );
  }
}

// lib/features/profile/profile_screen.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../providers/auth_provider.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/loading_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _userCtrl;
  bool _profileLoading = false;

  final _passFormKey = GlobalKey<FormState>();
  final _currPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confPassCtrl = TextEditingController();
  bool _passLoading = false;
  bool _showCurrPass = false;
  bool _showNewPass = false;
  bool _showConfPass = false;

  Uint8List? _selectedImageBytes;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _userCtrl = TextEditingController(text: user?.username ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _currPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confPassCtrl.dispose();
    super.dispose();
  }

  // --- Logic Functions (Tetap Sama) ---
  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    void pickFrom(ImageSource source) async {
      final picked = await picker.pickImage(source: source, imageQuality: 80, maxWidth: 512);
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      setState(() { _selectedImageBytes = bytes; _isUploadingPhoto = true; });
      final success = await context.read<AuthProvider>().updatePhoto(
        imageFile: kIsWeb ? null : File(picked.path),
        imageBytes: bytes,
        imageFilename: picked.name,
      );
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
      showAppSnackBar(context, message: success ? 'Foto profil diperbarui.' : context.read<AuthProvider>().errorMessage, type: success ? SnackBarType.success : SnackBarType.error);
    }
    if (kIsWeb) { pickFrom(ImageSource.gallery); return; }
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(leading: const Icon(Icons.photo_library_rounded), title: const Text('Pilih dari Galeri'), onTap: () { Navigator.pop(ctx); pickFrom(ImageSource.gallery); }),
            ListTile(leading: const Icon(Icons.camera_alt_rounded), title: const Text('Ambil Foto'), onTap: () { Navigator.pop(ctx); pickFrom(ImageSource.camera); }),
          ]),
        ),
      ),
    );
  }

  Future<void> _submitProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    setState(() => _profileLoading = true);
    final success = await context.read<AuthProvider>().updateProfile(name: _nameCtrl.text.trim(), username: _userCtrl.text.trim());
    if (!mounted) return;
    setState(() => _profileLoading = false);
    showAppSnackBar(context, message: success ? 'Profil diperbarui.' : context.read<AuthProvider>().errorMessage, type: success ? SnackBarType.success : SnackBarType.error);
  }

  Future<void> _submitPassword() async {
    if (!_passFormKey.currentState!.validate()) return;
    setState(() => _passLoading = true);
    final success = await context.read<AuthProvider>().updatePassword(currentPassword: _currPassCtrl.text.trim(), newPassword: _newPassCtrl.text.trim());
    if (!mounted) return;
    setState(() => _passLoading = false);
    showAppSnackBar(context, message: success ? 'Kata sandi diubah.' : context.read<AuthProvider>().errorMessage, type: success ? SnackBarType.success : SnackBarType.error);
    if (success) { _currPassCtrl.clear(); _newPassCtrl.clear(); _confPassCtrl.clear(); }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Keluar?'),
        content: const Text('Apakah kamu yakin ingin mengakhiri sesi ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.redAccent), onPressed: () => Navigator.pop(d, true), child: const Text('Ya, Keluar')),
        ],
      ),
    );
    if (confirmed == true && mounted) { await context.read<AuthProvider>().logout(); if (mounted) context.go(RouteConstants.login); }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final provider = context.watch<AuthProvider>();
    final user = provider.user;

    const Color primaryColor = Color(0xFF1A1C2E);
    const Color accentColor = Color(0xFF7C4DFF);

    if (provider.status == AuthStatus.loading && user == null) {
      return const Scaffold(body: LoadingWidget());
    }

    return Scaffold(
      backgroundColor: primaryColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header Premium ──
            Container(
              height: size.height * 0.38,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primaryColor, Color(0xFF2D3154)],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Toolbar Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Text('PROFIL SAYA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                          IconButton(
                            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
                            onPressed: _logout,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Avatar & Info
                    _buildAvatar(user, accentColor),
                    const SizedBox(height: 16),
                    Text(user?.name ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('@${user?.username ?? ''}', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)),
                  ],
                ),
              ),
            ),

            // ── Content Card (Overlapping) ──
            Container(
              transform: Matrix4.translationValues(0, -30, 0),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40)),
              ),
              padding: const EdgeInsets.fromLTRB(32, 40, 32, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Data Personal', Icons.person_rounded, accentColor),
                  const SizedBox(height: 24),
                  Form(
                    key: _profileFormKey,
                    child: Column(children: [
                      _buildInputField(controller: _nameCtrl, label: 'Nama Lengkap', icon: Icons.badge_outlined, accentColor: accentColor),
                      const SizedBox(height: 16),
                      _buildInputField(controller: _userCtrl, label: 'Username', icon: Icons.alternate_email_rounded, accentColor: accentColor),
                      const SizedBox(height: 24),
                      _buildGradientButton(onPressed: _profileLoading ? null : _submitProfile, isLoading: _profileLoading, label: 'SIMPAN PROFIL', accentColor: accentColor),
                    ]),
                  ),
                  const SizedBox(height: 48),
                  _buildSectionHeader('Keamanan Akun', Icons.security_rounded, Colors.orange),
                  const SizedBox(height: 24),
                  Form(
                    key: _passFormKey,
                    child: Column(children: [
                      _buildInputField(controller: _currPassCtrl, label: 'Sandi Saat Ini', icon: Icons.lock_outline_rounded, accentColor: Colors.orange, isPassword: true, isVisible: _showCurrPass, onToggle: () => setState(() => _showCurrPass = !_showCurrPass)),
                      const SizedBox(height: 16),
                      _buildInputField(controller: _newPassCtrl, label: 'Sandi Baru', icon: Icons.key_rounded, accentColor: Colors.orange, isPassword: true, isVisible: _showNewPass, onToggle: () => setState(() => _showNewPass = !_showNewPass)),
                      const SizedBox(height: 24),
                      _buildGradientButton(onPressed: _passLoading ? null : _submitPassword, isLoading: _passLoading, label: 'UPDATE KATA SANDI', accentColor: Colors.orange),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI Component Helpers ---

  Widget _buildAvatar(user, Color accent) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.2), width: 2)),
          child: CircleAvatar(
            radius: 55,
            backgroundColor: Colors.white10,
            backgroundImage: _selectedImageBytes != null
                ? MemoryImage(_selectedImageBytes!) as ImageProvider
                : (user?.urlPhoto != null ? NetworkImage(user!.urlPhoto!) : null),
            child: (_selectedImageBytes == null && user?.urlPhoto == null)
                ? const Icon(Icons.person_rounded, size: 50, color: Colors.white24)
                : null,
          ),
        ),
        if (_isUploadingPhoto)
          const Positioned.fill(child: Center(child: CircularProgressIndicator(color: Colors.white))),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: _isUploadingPhoto ? null : _pickPhoto,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(Icons.camera_alt_rounded, color: accent, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(children: [
      Icon(icon, color: color, size: 22),
      const SizedBox(width: 12),
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _buildInputField({required TextEditingController controller, required String label, required IconData icon, required Color accentColor, bool isPassword = false, bool isVisible = false, VoidCallback? onToggle}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !isVisible,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
          prefixIcon: Icon(icon, color: accentColor.withOpacity(0.7), size: 20),
          suffixIcon: isPassword ? IconButton(icon: Icon(isVisible ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 20), onPressed: onToggle) : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (v) => (v == null || v.isEmpty) ? '$label wajib diisi' : null,
      ),
    );
  }

  Widget _buildGradientButton({required VoidCallback? onPressed, required bool isLoading, required String label, required Color accentColor}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [accentColor, accentColor.withOpacity(0.7)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: accentColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
              : Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 13)),
        ),
      ),
    );
  }
}
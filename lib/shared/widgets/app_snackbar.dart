// lib/shared/widgets/app_snackbar.dart

import 'package:flutter/material.dart';

enum SnackBarType { success, error, info, warning }

void showAppSnackBar(
    BuildContext context, {
      required String message,
      SnackBarType type = SnackBarType.info,
    }) {
  // Palet warna Premium: (Color Utama, Color Latar Belakang)
  final colors = {
    SnackBarType.success: (const Color(0xFF10B981), const Color(0xFF064E3B)), // Emerald Dark
    SnackBarType.error:   (const Color(0xFFEF4444), const Color(0xFF450A0A)), // Rose Dark
    SnackBarType.warning: (const Color(0xFFF59E0B), const Color(0xFF451A03)), // Amber Dark
    SnackBarType.info:    (const Color(0xFF7C4DFF), const Color(0xFF1A1C2E)), // Electric Violet & Deep Indigo
  };

  final icons = {
    SnackBarType.success: Icons.check_circle_rounded,
    SnackBarType.error:   Icons.error_rounded,
    SnackBarType.warning: Icons.warning_rounded,
    SnackBarType.info:    Icons.bolt_rounded, // Pakai icon bolt biar keren
  };

  final (accentColor, primaryBg) = colors[type]!;
  final icon = icons[type]!;

  final messenger = ScaffoldMessenger.of(context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        backgroundColor: Colors.transparent, // Kita pakai Container untuk gradient/shadow kustom
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 30), // Lebih tinggi sedikit dari bawah
        padding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: primaryBg, // Gunakan Deep Indigo sebagai dasar untuk Info
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accentColor.withOpacity(0.3), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon Badge dengan Glow
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 16),
              // Teks Pesan
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.name.toUpperCase(),
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Tombol Close Minimalis
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, color: Colors.white38, size: 18),
                onPressed: () => messenger.hideCurrentSnackBar(),
              ),
            ],
          ),
        ),
      ),
    );
}
// lib/shared/widgets/top_app_bar_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class TopAppBarMenuItem {
  const TopAppBarMenuItem({
    required this.text,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
  });

  final String text;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;
}

class TopAppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  const TopAppBarWidget({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.menuItems = const [],
    this.showThemeToggle = true,
    this.withSearch = false,
    this.onSearchChanged,
    this.searchHint = 'Cari...',
  });

  final String title;
  final bool showBackButton;
  final List<TopAppBarMenuItem> menuItems;
  final bool showThemeToggle;
  final bool withSearch;
  final ValueChanged<String>? onSearchChanged;
  final String searchHint;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<TopAppBarWidget> createState() => _TopAppBarWidgetState();
}

class _TopAppBarWidgetState extends State<TopAppBarWidget> {
  bool _isSearching = false;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _closeSearch() {
    setState(() => _isSearching = false);
    _searchCtrl.clear();
    widget.onSearchChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    // Warna tema premium
    const Color primaryIndigo = Color(0xFF1A1C2E);
    const Color accentViolet = Color(0xFF7C4DFF);

    // ── Mode Pencarian ──────────────────────────────
    if (_isSearching) {
      return AppBar(
        backgroundColor: primaryIndigo,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: _closeSearch,
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchCtrl,
            autofocus: true,
            style: const TextStyle(fontSize: 15, color: Colors.white),
            decoration: InputDecoration(
              hintText: widget.searchHint,
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
              border: InputBorder.none,
              prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.5), size: 20),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onChanged: widget.onSearchChanged,
          ),
        ),
        actions: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchCtrl,
            builder: (context, value, _) {
              return value.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () {
                  _searchCtrl.clear();
                  widget.onSearchChanged?.call('');
                },
              )
                  : const SizedBox(width: 48);
            },
          ),
        ],
      );
    }

    // ── Mode Normal ─────────────────────────────────
    return AppBar(
      backgroundColor: primaryIndigo,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: Text(
        widget.title.toUpperCase(), // All caps untuk look premium
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 14,
          letterSpacing: 2,
        ),
      ),
      leading: widget.showBackButton
          ? IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        onPressed: () => Navigator.maybePop(context),
      )
          : null,
      actions: [
        // Tombol Search
        if (widget.withSearch)
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: () => setState(() => _isSearching = true),
          ),

        // Tombol Light/Dark Toggle
        if (widget.showThemeToggle)
          IconButton(
            icon: Icon(
              themeProvider.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
              size: 22,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),

        // Menu Tambahan
        if (widget.menuItems.isNotEmpty)
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
            position: PopupMenuPosition.under,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            onSelected: (i) => widget.menuItems[i].onTap(),
            itemBuilder: (_) => List.generate(
              widget.menuItems.length,
                  (i) => PopupMenuItem<int>(
                value: i,
                child: Row(
                  children: [
                    Icon(
                      widget.menuItems[i].icon,
                      size: 18,
                      color: widget.menuItems[i].isDestructive ? Colors.redAccent : primaryIndigo,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      widget.menuItems[i].text,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: widget.menuItems[i].isDestructive ? Colors.redAccent : primaryIndigo,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}
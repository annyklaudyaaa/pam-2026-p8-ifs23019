// lib/features/todos/todos_detail_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/todo_provider.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';

class TodosDetailScreen extends StatefulWidget {
  const TodosDetailScreen({super.key, required this.todoId});
  final String todoId;

  @override
  State<TodosDetailScreen> createState() => _TodosDetailScreenState();
}

class _TodosDetailScreenState extends State<TodosDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final token = context.read<AuthProvider>().authToken ?? '';
    context.read<TodoProvider>().loadTodoById(authToken: token, todoId: widget.todoId);
  }

  Future<void> _pickCover() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 1024);
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    final token = context.read<AuthProvider>().authToken ?? '';
    final provider = context.read<TodoProvider>();

    final success = await provider.updateCover(
      authToken: token,
      todoId: widget.todoId,
      imageFile: kIsWeb ? null : File(picked.path),
      imageBytes: bytes,
      imageFilename: picked.name,
    );

    if (!mounted) return;
    if (success) {
      showAppSnackBar(context, message: 'Cover berhasil diperbarui.', type: SnackBarType.success);
    } else {
      showAppSnackBar(context, message: provider.errorMessage, type: SnackBarType.error);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus Tugas?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Data yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final token = context.read<AuthProvider>().authToken ?? '';
      final success = await context.read<TodoProvider>().removeTodo(authToken: token, todoId: widget.todoId);
      if (success && mounted) {
        showAppSnackBar(context, message: 'Tugas berhasil dihapus.', type: SnackBarType.success);
        context.go(RouteConstants.todos);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final provider = context.watch<TodoProvider>();
    const Color primaryColor = Color(0xFF1A1C2E);
    const Color accentColor = Color(0xFF7C4DFF);

    if (provider.status == TodoStatus.loading || provider.status == TodoStatus.initial) {
      return const Scaffold(body: LoadingWidget());
    }

    if (provider.status == TodoStatus.error) {
      return Scaffold(body: AppErrorWidget(message: provider.errorMessage, onRetry: _loadData));
    }

    final todo = provider.selectedTodo;
    if (todo == null) {
      return const Scaffold(body: Center(child: Text('Data tidak ditemukan.')));
    }

    return Scaffold(
      backgroundColor: primaryColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header Premium ──
            Container(
              height: size.height * 0.22,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryColor, Color(0xFF2D3154)],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                        onPressed: () => context.go(RouteConstants.todos),
                      ),
                      const Text(
                        'DETAIL TUGAS',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                      ),
                      _buildMenuButton(todo, accentColor),
                    ],
                  ),
                ),
              ),
            ),

            // ── Content Card (Overlapping) ──
            Container(
              transform: Matrix4.translationValues(0, -20, 0),
              width: double.infinity,
              constraints: BoxConstraints(minHeight: size.height * 0.8),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40)),
              ),
              padding: const EdgeInsets.fromLTRB(28, 40, 28, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Cover Image ──
                  _buildCoverSection(todo, accentColor),
                  const SizedBox(height: 32),

                  // ── Title & Status ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatusBadge(isDone: todo.isDone),
                      Text(
                        'ID: ${todo.id.substring(0, 5)}...',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    todo.title,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: primaryColor),
                  ),
                  const SizedBox(height: 24),

                  // ── Description Box ──
                  const Text(
                    'Catatan / Deskripsi',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Text(
                      todo.description,
                      style: const TextStyle(fontSize: 16, height: 1.6, color: Color(0xFF475569)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(todo, Color accent) {
    return PopupMenuButton(
      icon: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (value) async {
        if (value == 'edit') {
          final edited = await context.push<bool>(RouteConstants.todosEdit(todo.id));
          if (edited == true && mounted) _loadData();
        } else if (value == 'delete') {
          _confirmDelete();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_rounded, size: 20), SizedBox(width: 12), Text('Edit Tugas')])),
        const PopupMenuItem(
          value: 'delete',
          child: Row(children: [Icon(Icons.delete_rounded, size: 20, color: Colors.redAccent), SizedBox(width: 12), Text('Hapus', style: TextStyle(color: Colors.redAccent))]),
        ),
      ],
    );
  }

  Widget _buildCoverSection(todo, Color accent) {
    return GestureDetector(
      onTap: _pickCover,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              todo.urlCover != null
                  ? Image.network(todo.urlCover!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _buildPlaceholder())
                  : _buildPlaceholder(),
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: accent.withOpacity(0.9), borderRadius: BorderRadius.circular(12)),
                  child: const Row(
                    children: [
                      Icon(Icons.camera_enhance_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text('GANTI COVER', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_search_rounded, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text('Belum ada cover', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isDone;
  const _StatusBadge({required this.isDone});

  @override
  Widget build(BuildContext context) {
    final color = isDone ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Text(
            isDone ? 'SELESAI' : 'PROSES',
            style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}
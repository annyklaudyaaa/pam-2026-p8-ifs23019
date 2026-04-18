// lib/features/todos/todos_edit_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/todo_provider.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/loading_widget.dart';

class TodosEditScreen extends StatefulWidget {
  const TodosEditScreen({super.key, required this.todoId});
  final String todoId;

  @override
  State<TodosEditScreen> createState() => _TodosEditScreenState();
}

class _TodosEditScreenState extends State<TodosEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isDone = false;
  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().authToken ?? '';
      context.read<TodoProvider>().loadTodoById(authToken: token, todoId: widget.todoId);
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _populateForm() {
    if (_isInitialized) return;
    final todo = context.read<TodoProvider>().selectedTodo;
    if (todo == null) return;
    _titleCtrl.text = todo.title;
    _descCtrl.text = todo.description;
    _isDone = todo.isDone;
    _isInitialized = true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final token = context.read<AuthProvider>().authToken ?? '';
    final success = await context.read<TodoProvider>().editTodo(
      authToken: token,
      todoId: widget.todoId,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      isDone: _isDone,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      showAppSnackBar(context, message: 'Tugas berhasil diperbarui!', type: SnackBarType.success);
      Navigator.of(context).pop(true);
    } else {
      showAppSnackBar(context, message: context.read<TodoProvider>().errorMessage, type: SnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final provider = context.watch<TodoProvider>();
    const Color primaryColor = Color(0xFF1A1C2E); // Deep Indigo
    const Color accentColor = Color(0xFF7C4DFF); // Electric Violet

    if (provider.selectedTodo != null) _populateForm();

    return Scaffold(
      backgroundColor: primaryColor,
      body: provider.selectedTodo == null
          ? const LoadingWidget(message: 'Memuat data...')
          : SingleChildScrollView(
        child: Column(
          children: [
            // ── Header Visual ──
            Container(
              height: size.height * 0.25,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryColor, Color(0xFF2D3154)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -30,
                    left: -30,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.03),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Spacer(),
                          const Text(
                            'Edit Tugas',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Form (Overlapping Card) ──
            Container(
              transform: Matrix4.translationValues(0, -20, 0),
              width: double.infinity,
              constraints: BoxConstraints(minHeight: size.height * 0.75),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40)),
              ),
              padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Perbarui Informasi',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryColor.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 32),

                    _buildLabel('Judul Tugas'),
                    _buildInputField(
                      controller: _titleCtrl,
                      hint: 'Judul tugas',
                      icon: Icons.title_rounded,
                      accentColor: accentColor,
                    ),
                    const SizedBox(height: 24),

                    _buildLabel('Catatan / Deskripsi'),
                    _buildInputField(
                      controller: _descCtrl,
                      hint: 'Detail tugas...',
                      icon: Icons.description_rounded,
                      accentColor: accentColor,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 24),

                    _buildLabel('Status Penyelesaian'),
                    _buildStatusCard(accentColor),
                    const SizedBox(height: 48),

                    // Simpan Button (Gradient)
                    GestureDetector(
                      onTap: _isLoading ? null : _submit,
                      child: Container(
                        height: 56,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [accentColor, Color(0xFF9E7AFF)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                          )
                              : const Text(
                            'SIMPAN PERUBAHAN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Helpers ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black54),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color accentColor,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
          prefixIcon: Padding(
            padding: EdgeInsets.only(bottom: maxLines > 1 ? 80 : 0),
            child: Icon(icon, color: accentColor.withOpacity(0.7), size: 22),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        validator: (v) => (v == null || v.isEmpty) ? 'Bagian ini wajib diisi' : null,
      ),
    );
  }

  Widget _buildStatusCard(Color accentColor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: SwitchListTile(
        title: const Text('Tandai Selesai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(
          _isDone ? 'Tugas ini sudah dikerjakan' : 'Tugas ini masih tertunda',
          style: TextStyle(fontSize: 12, color: _isDone ? Colors.green : Colors.grey),
        ),
        activeColor: Colors.green,
        value: _isDone,
        onChanged: (v) => setState(() => _isDone = v),
      ),
    );
  }
}
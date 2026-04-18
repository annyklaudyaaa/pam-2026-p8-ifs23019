// lib/features/todos/todos_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/todo_provider.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';

enum TodoFilter { all, done, pending }

class TodosScreen extends StatefulWidget {
  const TodosScreen({super.key});

  @override
  State<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends State<TodosScreen> {
  TodoFilter _currentFilter = TodoFilter.all;
  final ScrollController _scrollController = ScrollController();
  bool _isSearching = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.9) {
      final token = context.read<AuthProvider>().authToken;
      if (token != null) {
        context.read<TodoProvider>().loadTodos(authToken: token, isRefresh: false);
      }
    }
  }

  void _loadData() {
    final token = context.read<AuthProvider>().authToken;
    if (token != null) {
      context.read<TodoProvider>().loadTodos(authToken: token, isRefresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final provider = context.watch<TodoProvider>();
    final token = context.read<AuthProvider>().authToken ?? '';

    const Color primaryColor = Color(0xFF1A1C2E);
    const Color accentColor = Color(0xFF7C4DFF);

    var displayTodos = provider.todos;
    if (_currentFilter == TodoFilter.done) {
      displayTodos = displayTodos.where((t) => t.isDone).toList();
    } else if (_currentFilter == TodoFilter.pending) {
      displayTodos = displayTodos.where((t) => !t.isDone).toList();
    }

    return Scaffold(
      backgroundColor: primaryColor,
      floatingActionButton: _buildFAB(accentColor),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // ── Header Indigo dengan Search ──
            SliverAppBar(
              expandedHeight: 140,
              pinned: true,
              backgroundColor: primaryColor,
              elevation: 0,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [primaryColor, Color(0xFF2D3154)],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Todo Saya',
                                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
                              ),
                              _buildSearchToggle(accentColor),
                            ],
                          ),
                          if (_isSearching)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: _buildSearchBar(accentColor),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Daftar Tugas (Overlapping Card) ──
            SliverToBoxAdapter(
              child: Container(
                transform: Matrix4.translationValues(0, -20, 0),
                width: double.infinity,
                constraints: BoxConstraints(minHeight: size.height),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(40)),
                ),
                child: Column(
                  children: [
                    // Filter Tab
                    _buildFilterBar(accentColor),

                    // Content Logic
                    if ((provider.status == TodoStatus.loading || provider.status == TodoStatus.initial) && provider.todos.isEmpty)
                      const Padding(padding: EdgeInsets.only(top: 100), child: LoadingWidget())
                    else if (provider.status == TodoStatus.error && provider.todos.isEmpty)
                      AppErrorWidget(message: provider.errorMessage, onRetry: _loadData)
                    else if (displayTodos.isEmpty)
                        _buildEmptyState(accentColor)
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                          itemCount: displayTodos.length + (provider.hasMore ? 1 : 0),
                          separatorBuilder: (_, __) => const SizedBox(height: 16),
                          itemBuilder: (ctx, i) {
                            if (i == displayTodos.length) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            final todo = displayTodos[i];
                            return _TodoCard(
                              todo: todo,
                              onTap: () => context.push(RouteConstants.todosDetail(todo.id)).then((_) => _loadData()),
                              onToggle: () async {
                                final success = await provider.editTodo(
                                  authToken: token,
                                  todoId: todo.id,
                                  title: todo.title,
                                  description: todo.description,
                                  isDone: !todo.isDone,
                                );
                                if (!success && mounted) {
                                  showAppSnackBar(context, message: provider.errorMessage, type: SnackBarType.error);
                                }
                              },
                            );
                          },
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

  // --- Widget Builders ---

  Widget _buildSearchToggle(Color accent) {
    return GestureDetector(
      onTap: () => setState(() {
        _isSearching = !_isSearching;
        if (!_isSearching) {
          _searchCtrl.clear();
          context.read<TodoProvider>().updateSearchQuery('');
        }
      }),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildSearchBar(Color accent) {
    return Container(
      height: 45,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => context.read<TodoProvider>().updateSearchQuery(v),
        decoration: InputDecoration(
          hintText: 'Cari tugas...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: accent, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _buildFilterBar(Color accent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _FilterChip(label: 'Semua', isActive: _currentFilter == TodoFilter.all, onTap: () => setState(() => _currentFilter = TodoFilter.all), accentColor: accent),
          _FilterChip(label: 'Proses', isActive: _currentFilter == TodoFilter.pending, onTap: () => setState(() => _currentFilter = TodoFilter.pending), accentColor: accent),
          _FilterChip(label: 'Selesai', isActive: _currentFilter == TodoFilter.done, onTap: () => setState(() => _currentFilter = TodoFilter.done), accentColor: accent),
        ],
      ),
    );
  }

  Widget _buildFAB(Color accent) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [accent, const Color(0xFF9E7AFF)]),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: accent.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: FloatingActionButton.extended(
        onPressed: () => context.push(RouteConstants.todosAdd).then((_) => _loadData()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: const Icon(Icons.add_task_rounded, color: Colors.white),
        label: const Text('TUGAS BARU', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }

  Widget _buildEmptyState(Color accent) {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(Icons.auto_awesome_motion_rounded, size: 80, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          const Text('Tidak ada tugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black38)),
        ],
      ),
    );
  }
}

// --- Specialized Components ---

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color accentColor;

  const _FilterChip({required this.label, required this.isActive, required this.onTap, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? accentColor : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [if (isActive) BoxShadow(color: accentColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
          border: Border.all(color: isActive ? accentColor : Colors.grey.shade200),
        ),
        child: Text(
          label,
          style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }
}

class _TodoCard extends StatelessWidget {
  final dynamic todo;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const _TodoCard({required this.todo, required this.onTap, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: todo.isDone ? const Color(0xFF10B981) : Colors.transparent,
                  border: Border.all(color: todo.isDone ? const Color(0xFF10B981) : Colors.grey.shade300, width: 2),
                ),
                child: Icon(Icons.check_rounded, size: 18, color: todo.isDone ? Colors.white : Colors.transparent),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    todo.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: todo.isDone ? TextDecoration.lineThrough : null,
                      color: todo.isDone ? Colors.grey : const Color(0xFF1A1C2E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    todo.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.black12),
          ],
        ),
      ),
    );
  }
}
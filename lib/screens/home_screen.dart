// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_bar.dart';
import '../widgets/stats_bar.dart';
import '../widgets/todo_card.dart';
import 'add_edit_todo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddTodo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddEditTodoScreen(),
    );
  }

  void _openEditTodo(Todo todo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditTodoScreen(todo: todo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();
    final todos = provider.todos;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
              child: Row(
                children: [
                  if (!_isSearching) ...[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TaskFlow',
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(fontSize: 28),
                          ),
                          Text(
                            _getGreeting(),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _isSearching = true),
                      icon: const Icon(Icons.search_rounded),
                      color: AppTheme.textSecondary,
                    ),
                    if (provider.completedCount > 0)
                      PopupMenuButton<String>(
                        color: AppTheme.surfaceLight,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        icon: const Icon(Icons.more_vert_rounded,
                            color: AppTheme.textSecondary),
                        onSelected: (value) {
                          if (value == 'clear') {
                            _confirmClearCompleted(context, provider);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'clear',
                            child: Row(
                              children: const [
                                Icon(Icons.delete_sweep_rounded,
                                    size: 16, color: AppTheme.error),
                                SizedBox(width: 10),
                                Text('Clear Completed',
                                    style: TextStyle(
                                        color: AppTheme.error, fontSize: 13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ] else ...[
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: provider.setSearchQuery,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search tasks...',
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: AppTheme.textSecondary, size: 18),
                          suffixIcon: GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                              setState(() => _isSearching = false);
                            },
                            child: const Icon(Icons.close_rounded,
                                color: AppTheme.textSecondary, size: 18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Stats
            const SizedBox(height: 12),
            StatsBar(provider: provider),

            // Filter Bar
            const FilterBar(),

            // Todo List
            Expanded(
              child: todos.isEmpty
                  ? _buildEmptyState(provider)
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: todos.length,
                      itemBuilder: (context, index) {
                        final todo = todos[index];
                        return TodoCard(
                          key: ValueKey(todo.id),
                          todo: todo,
                          onToggle: () => provider.toggleComplete(todo.id),
                          onDelete: () => provider.deleteTodo(todo.id),
                          onTap: () => _openEditTodo(todo),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTodo,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Task',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildEmptyState(TodoProvider provider) {
    final isFiltered = provider.filter != FilterType.all ||
        provider.searchQuery.isNotEmpty;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              isFiltered
                  ? Icons.search_off_rounded
                  : Icons.check_circle_outline_rounded,
              size: 40,
              color: AppTheme.primary.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isFiltered ? 'No tasks found' : 'No tasks yet!',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            isFiltered
                ? 'Try a different filter or search'
                : 'Tap + to add your first task',
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning! 🌤';
    if (hour < 17) return 'Good afternoon! ☀️';
    return 'Good evening! 🌙';
  }

  void _confirmClearCompleted(BuildContext context, TodoProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Completed?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Delete all ${provider.completedCount} completed tasks?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              provider.clearCompleted();
              Navigator.pop(context);
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

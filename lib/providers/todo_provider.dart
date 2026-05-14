// lib/providers/todo_provider.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

enum FilterType { all, active, completed }
enum SortType { createdAt, priority, dueDate }

class TodoProvider extends ChangeNotifier {
  List<Todo> _todos = [];
  FilterType _filter = FilterType.all;
  SortType _sortBy = SortType.createdAt;
  String _searchQuery = '';

  List<Todo> get todos => _filteredAndSorted;
  FilterType get filter => _filter;
  SortType get sortBy => _sortBy;
  String get searchQuery => _searchQuery;

  int get totalCount => _todos.length;
  int get completedCount => _todos.where((t) => t.isCompleted).length;
  int get activeCount => _todos.where((t) => !t.isCompleted).length;

  List<Todo> get _filteredAndSorted {
    List<Todo> result = List.from(_todos);

    // Apply search
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              (t.description
                      ?.toLowerCase()
                      .contains(_searchQuery.toLowerCase()) ??
                  false))
          .toList();
    }

    // Apply filter
    switch (_filter) {
      case FilterType.active:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case FilterType.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case FilterType.all:
        break;
    }

    // Apply sort
    switch (_sortBy) {
      case SortType.createdAt:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortType.priority:
        result.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case SortType.dueDate:
        result.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
    }

    return result;
  }

  TodoProvider() {
    _loadFromPrefs();
  }

  void addTodo(Todo todo) {
    _todos.insert(0, todo);
    _saveToPrefs();
    notifyListeners();
  }

  void updateTodo(Todo updatedTodo) {
    final index = _todos.indexWhere((t) => t.id == updatedTodo.id);
    if (index != -1) {
      _todos[index] = updatedTodo;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void deleteTodo(String id) {
    _todos.removeWhere((t) => t.id == id);
    _saveToPrefs();
    notifyListeners();
  }

  void toggleComplete(String id) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      _todos[index].isCompleted = !_todos[index].isCompleted;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void clearCompleted() {
    _todos.removeWhere((t) => t.isCompleted);
    _saveToPrefs();
    notifyListeners();
  }

  void setFilter(FilterType filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSortBy(SortType sort) {
    _sortBy = sort;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _todos.map((t) => jsonEncode(t.toJson())).toList();
    await prefs.setStringList('todos', jsonList);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('todos') ?? [];
    _todos = jsonList.map((s) => Todo.fromJson(jsonDecode(s))).toList();
    notifyListeners();
  }
}

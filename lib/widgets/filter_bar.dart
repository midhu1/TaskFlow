// lib/widgets/filter_bar.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../theme/app_theme.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: FilterType.values.map((filter) {
                  final isSelected = provider.filter == filter;
                  final label = filter.name[0].toUpperCase() +
                      filter.name.substring(1);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => provider.setFilter(filter),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textSecondary,
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Sort button
          PopupMenuButton<SortType>(
            onSelected: provider.setSortBy,
            color: AppTheme.surfaceLight,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            icon: const Icon(Icons.sort_rounded, color: AppTheme.textSecondary),
            itemBuilder: (context) => [
              _buildMenuItem(SortType.createdAt, 'Date Created',
                  Icons.calendar_today_rounded, provider.sortBy),
              _buildMenuItem(SortType.priority, 'Priority',
                  Icons.flag_rounded, provider.sortBy),
              _buildMenuItem(SortType.dueDate, 'Due Date',
                  Icons.schedule_rounded, provider.sortBy),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<SortType> _buildMenuItem(
      SortType sort, String label, IconData icon, SortType current) {
    final isSelected = current == sort;
    return PopupMenuItem(
      value: sort,
      child: Row(
        children: [
          Icon(icon,
              size: 16,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
              fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 13,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            const Icon(Icons.check_rounded,
                size: 14, color: AppTheme.primary),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:todsolist/screens/secure_notes_page.dart';
import '../models/todo_item.dart';
import '../utils/constants.dart';

class AppSidebar extends StatelessWidget {
  final bool isDark;
  final List<TodoItem> todos;
  final String selectedCategory;
  final String selectedFilter;
  final Function(String) onCategorySelected;
  final Function(String) onFilterSelected;

  const AppSidebar({
    Key? key,
    required this.isDark,
    required this.todos,
    required this.selectedCategory,
    required this.selectedFilter,
    required this.onCategorySelected,
    required this.onFilterSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 900;

    return SafeArea(
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF121212) : Colors.white,
          border: Border(
            right: BorderSide(
              color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLogo(),
                  const SizedBox(height: 24),
                  _buildStatsCard(),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSectionTitle('CATEGORIES'),
                  const SizedBox(height: 12),
                  ...AppConstants.categories.map(
                    (category) =>
                        _buildCategoryItem(category, context, isMobile),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('FILTERS'),
                  const SizedBox(height: 12),
                  ...AppConstants.filters.map(
                    (filter) => _buildFilterItem(filter, context, isMobile),
                  ),

                  // ← TAMBAHKAN INI: Secure Notes Section
                  const SizedBox(height: 24),
                  _buildSectionTitle('SECURE'),
                  const SizedBox(height: 12),
                  _buildSecureNotesItem(context, isMobile),
                  // ← SAMPAI SINI
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecureNotesItem(BuildContext context, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (isMobile) {
              Navigator.of(context).pop(); // Close drawer first
            }
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SecureNotesPage()));
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.security_rounded,
                  size: 18,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Secure Notes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: isDark
                          ? Colors.grey[300]
                          : const Color(0xFF374151),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.lock,
                    size: 12,
                    color: Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'TaskFlow',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCard() {
    final activeCount = todos.where((todo) => !todo.isCompleted).length;
    final completedCount = todos.where((todo) => todo.isCompleted).length;
    final overdueCount = todos.where((todo) {
      if (todo.isCompleted) return false;
      if (todo.dueDate == null) return false;
      return todo.dueDate!.isBefore(DateTime.now());
    }).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatItem('Active', activeCount, const Color(0xFF6366F1)),
          _buildStatItem('Done', completedCount, const Color(0xFF10B981)),
          _buildStatItem('Overdue', overdueCount, const Color(0xFFEF4444)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.grey[500] : Colors.grey[600],
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildCategoryItem(
    String category,
    BuildContext context,
    bool isMobile,
  ) {
    final isSelected = selectedCategory == category;
    final count = category == 'All'
        ? todos.length
        : todos.where((t) => t.category == category).length;
    final icon = AppConstants.getCategoryIcon(category);
    final color = AppConstants.getCategoryColor(category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            onCategorySelected(category);
            if (isMobile) {
              Navigator.of(context).pop();
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? color.withOpacity(0.15) : color.withOpacity(0.1))
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected
                      ? color
                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected
                          ? color
                          : (isDark
                                ? Colors.grey[300]
                                : const Color(0xFF374151)),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withOpacity(0.2)
                        : (isDark
                              ? const Color(0xFF2A2A2A)
                              : const Color(0xFFF3F4F6)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? color
                          : (isDark ? Colors.grey[400] : Colors.grey[600]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterItem(String filter, BuildContext context, bool isMobile) {
    final isSelected = selectedFilter == filter;
    final icon = AppConstants.getFilterIcon(filter);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            onFilterSelected(filter);
            if (isMobile) {
              Navigator.of(context).pop();
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF3F4F6))
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected
                      ? const Color(0xFF6366F1)
                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                ),
                const SizedBox(width: 12),
                Text(
                  filter,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isSelected
                        ? const Color(0xFF6366F1)
                        : (isDark ? Colors.grey[300] : const Color(0xFF374151)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

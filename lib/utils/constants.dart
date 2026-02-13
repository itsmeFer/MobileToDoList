import 'package:flutter/material.dart';

class AppConstants {
  // Categories
  static const List<String> categories = [
    'All',
    'Personal',
    'Work',
    'Shopping',
    'Health',
    'Learning',
  ];

  // Priorities
  static const List<String> priorities = ['High', 'Medium', 'Low'];

  // Filters
  static const List<String> filters = ['All', 'Active', 'Completed'];

  // Category Icons
  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'All':
        return Icons.inbox_rounded;
      case 'Personal':
        return Icons.person_outline_rounded;
      case 'Work':
        return Icons.work_outline_rounded;
      case 'Shopping':
        return Icons.shopping_cart_outlined;
      case 'Health':
        return Icons.favorite_outline_rounded;
      case 'Learning':
        return Icons.school_outlined;
      default:
        return Icons.label_outline;
    }
  }

  // Category Colors
  static Color getCategoryColor(String category) {
    switch (category) {
      case 'All':
        return const Color(0xFF6366F1);
      case 'Personal':
        return const Color(0xFF8B5CF6);
      case 'Work':
        return const Color(0xFF3B82F6);
      case 'Shopping':
        return const Color(0xFFF59E0B);
      case 'Health':
        return const Color(0xFFEF4444);
      case 'Learning':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6B7280);
    }
  }

  // Priority Colors
  static Color getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFFEF4444);
      case 'Medium':
        return const Color(0xFFF59E0B);
      case 'Low':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6B7280);
    }
  }

  // Filter Icons
  static IconData getFilterIcon(String filter) {
    switch (filter) {
      case 'All':
        return Icons.inbox_rounded;
      case 'Active':
        return Icons.radio_button_unchecked;
      case 'Completed':
        return Icons.check_circle_outline;
      default:
        return Icons.filter_list;
    }
  }
}
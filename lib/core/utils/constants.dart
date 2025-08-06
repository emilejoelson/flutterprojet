import 'package:flutter/material.dart';

class AppConstants {
  // Colors
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color cardColor = Colors.white;
  static const Color textPrimaryColor = Color(0xFF333333);
  static const Color textSecondaryColor = Color(0xFF666666);
  static const Color completedColor = Color(0xFF4CAF50);
  static const Color deleteColor = Color(0xFFF44336);
  
  // Text Styles
  static const TextStyle headingStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );
  
  static const TextStyle titleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimaryColor,
  );
  
  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 14,
    color: textSecondaryColor,
  );
  
  static const TextStyle completedTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textSecondaryColor,
    decoration: TextDecoration.lineThrough,
  );
  
  // Spacing
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  
  // Border Radius
  static const double defaultRadius = 12.0;
  static const double smallRadius = 8.0;
  
  // App Strings
  static const String appTitle = 'Todo List';
  static const String addTodoTitle = 'Add New Todo';
  static const String editTodoTitle = 'Edit Todo';
  static const String titleHint = 'Enter todo title';
  static const String descriptionHint = 'Enter todo description (optional)';
  static const String saveButton = 'Save';
  static const String updateButton = 'Update';
  static const String cancelButton = 'Cancel';
  static const String deleteButton = 'Delete';
  static const String searchHint = 'Search todos...';
  static const String noTodosMessage = 'No todos yet. Add one to get started!';
  static const String allFilter = 'All';
  static const String completedFilter = 'Completed';
  static const String pendingFilter = 'Pending';
}
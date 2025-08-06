// lib/core/enums/filter_type.dart
import '../constants/app_strings.dart';

enum FilterType {
  all,
  completed,
  pending;

  String get displayName {
    switch (this) {
      case FilterType.all:
        return AppStrings.allTodos;
      case FilterType.completed:
        return AppStrings.completedTodos;
      case FilterType.pending:
        return AppStrings.pendingTodos;
    }
  }

  bool matchesTodo(bool isCompleted) {
    switch (this) {
      case FilterType.all:
        return true;
      case FilterType.completed:
        return isCompleted;
      case FilterType.pending:
        return !isCompleted;
    }
  }
}
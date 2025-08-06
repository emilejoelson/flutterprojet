// lib/data/models/todo_item.dart
import 'package:flutter/foundation.dart';

@immutable
class TodoItem {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Priority priority;
  final List<String> tags;

  const TodoItem({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.updatedAt,
    this.priority = Priority.medium,
    this.tags = const [],
  });

  /// Create a copy of the TodoItem with updated fields
  TodoItem copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    Priority? priority,
    List<String>? tags,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      priority: priority ?? this.priority,
      tags: tags ?? List.from(this.tags),
    );
  }

  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'priority': priority.name,
      'tags': tags,
    };
  }

  /// Create from map
  factory TodoItem.fromMap(Map<String, dynamic> map) {
    return TodoItem(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      isCompleted: map['isCompleted'] as bool? ?? false,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
      priority: Priority.fromString(map['priority'] as String? ?? 'medium'),
      tags: List<String>.from(map['tags'] as List<dynamic>? ?? []),
    );
  }

  /// Convert to JSON string
  String toJson() {
    return toMap().toString();
  }

  /// Create from JSON
  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem.fromMap(json);
  }

  /// Check if todo is overdue (for future use with due dates)
  bool get isOverdue => false; // Placeholder for future implementation

  /// Get completion status as string
  String get statusText => isCompleted ? 'Completed' : 'Pending';

  /// Check if todo was created today
  bool get isCreatedToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
           createdAt.month == now.month &&
           createdAt.day == now.day;
  }

  /// Check if todo was updated today
  bool get isUpdatedToday {
    if (updatedAt == null) return false;
    final now = DateTime.now();
    return updatedAt!.year == now.year &&
           updatedAt!.month == now.month &&
           updatedAt!.day == now.day;
  }

  /// Search in todo content
  bool containsQuery(String query) {
    final lowerQuery = query.toLowerCase();
    return title.toLowerCase().contains(lowerQuery) ||
           description.toLowerCase().contains(lowerQuery) ||
           tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TodoItem &&
           other.id == id &&
           other.title == title &&
           other.description == description &&
           other.isCompleted == isCompleted &&
           other.createdAt == createdAt &&
           other.updatedAt == updatedAt &&
           other.priority == priority &&
           listEquals(other.tags, tags);
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      isCompleted,
      createdAt,
      updatedAt,
      priority,
      Object.hashAll(tags),
    );
  }

  @override
  String toString() {
    return 'TodoItem(id: $id, title: $title, isCompleted: $isCompleted, priority: ${priority.name})';
  }
}

enum Priority {
  low,
  medium,
  high,
  urgent;

  static Priority fromString(String value) {
    return Priority.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => Priority.medium,
    );
  }

  String get displayName {
    switch (this) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
      case Priority.urgent:
        return 'Urgent';
    }
  }

  int get value {
    switch (this) {
      case Priority.low:
        return 1;
      case Priority.medium:
        return 2;
      case Priority.high:
        return 3;
      case Priority.urgent:
        return 4;
    }
  }
}
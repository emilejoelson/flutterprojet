import 'package:flutter/material.dart';
import '../../data-access/models/todo_item.dart';
import '../../core/utils/constants.dart';

class TodoCard extends StatelessWidget {
  final TodoItem todo;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TodoCard({
    Key? key,
    required this.todo,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: AppConstants.smallPadding,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.defaultPadding),
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => onToggleComplete(),
          activeColor: AppConstants.completedColor,
        ),
        title: Text(
          todo.title,
          style: todo.isCompleted
              ? AppConstants.completedTitleStyle
              : AppConstants.titleStyle,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (todo.description.isNotEmpty) ...[
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                todo.description,
                style: AppConstants.subtitleStyle.copyWith(
                  decoration: todo.isCompleted 
                      ? TextDecoration.lineThrough 
                      : null,
                ),
              ),
            ],
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              'Created: ${_formatDateTime(todo.createdAt)}',
              style: AppConstants.subtitleStyle.copyWith(fontSize: 12),
            ),
            if (todo.updatedAt != null)
              Text(
                'Updated: ${_formatDateTime(todo.updatedAt!)}',
                style: AppConstants.subtitleStyle.copyWith(fontSize: 12),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit),
              color: AppConstants.primaryColor,
              tooltip: 'Edit',
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete),
              color: AppConstants.deleteColor,
              tooltip: 'Delete',
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
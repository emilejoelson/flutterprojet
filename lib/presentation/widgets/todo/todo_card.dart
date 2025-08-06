// lib/presentation/widgets/todo/todo_card.dart
import 'package:flutter/material.dart';
import '../../../data-access/models/todo_item.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/date_time_extension.dart';

class TodoCard extends StatefulWidget {
  final TodoItem todo;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isSelected;
  final VoidCallback? onTap;

  const TodoCard({
    super.key,
    required this.todo,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
    this.isSelected = false,
    this.onTap,
  });

  @override
  State<TodoCard> createState() => _TodoCardState();
}

class _TodoCardState extends State<TodoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.marginMedium,
              vertical: AppDimensions.marginSmall,
            ),
            child: MouseRegion(
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: GestureDetector(
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTapCancel: _onTapCancel,
                onTap: widget.onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    gradient: widget.isSelected
                        ? LinearGradient(
                            colors: [
                              AppColors.primary.withOpacity(0.1),
                              AppColors.primary.withOpacity(0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : AppColors.cardGradient,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                    border: widget.isSelected
                        ? Border.all(color: AppColors.primary, width: 2)
                        : Border.all(color: AppColors.borderDark, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowDark.withOpacity(
                          _isHovered ? 0.3 : 0.1,
                        ),
                        blurRadius: _isHovered ? 8 : 4,
                        offset: Offset(0, _isHovered ? 4 : 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                      onTap: widget.onTap,
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Checkbox
                            _buildCheckbox(),
                            const SizedBox(width: AppDimensions.spaceMedium),
                            
                            // Content
                            Expanded(child: _buildContent()),
                            
                            // Actions
                            _buildActions(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCheckbox() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: Transform.scale(
        scale: 1.2,
        child: Checkbox(
          value: widget.todo.isCompleted,
          onChanged: (_) => widget.onToggleComplete(),
          activeColor: AppColors.completedTask,
          checkColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusExtraSmall),
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: widget.todo.isCompleted
                ? AppColors.textSecondaryDark
                : AppColors.textPrimaryDark,
            decoration: widget.todo.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            fontWeight: FontWeight.w600,
          ),
          child: Text(
            widget.todo.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        
        // Description
        if (widget.todo.description.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spaceSmall),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: widget.todo.isCompleted
                  ? AppColors.textHintDark
                  : AppColors.textSecondaryDark,
              decoration: widget.todo.isCompleted
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
            child: Text(
              widget.todo.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        
        const SizedBox(height: AppDimensions.spaceMedium),
        
        // Metadata
        _buildMetadata(),
      ],
    );
  }

  Widget _buildMetadata() {
    return Wrap(
      spacing: AppDimensions.spaceSmall,
      runSpacing: AppDimensions.spaceExtraSmall,
      children: [
        // Status chip
        _buildStatusChip(),
        
        // Created time
        _buildTimeChip(
          icon: Icons.access_time,
          text: widget.todo.createdAt.relativeTime,
          tooltip: '${AppStrings.createdAt}: ${widget.todo.createdAt.formatted}',
        ),
        
        // Updated time
        if (widget.todo.updatedAt != null)
          _buildTimeChip(
            icon: Icons.update,
            text: widget.todo.updatedAt!.relativeTime,
            tooltip: '${AppStrings.updatedAt}: ${widget.todo.updatedAt!.formatted}',
          ),
      ],
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: widget.todo.isCompleted
            ? AppColors.completedTask.withOpacity(0.2)
            : AppColors.pendingTask.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.todo.isCompleted ? Icons.check_circle : Icons.pending,
            size: AppDimensions.iconExtraSmall,
            color: widget.todo.isCompleted
                ? AppColors.completedTask
                : AppColors.pendingTask,
          ),
          const SizedBox(width: AppDimensions.spaceExtraSmall),
          Text(
            widget.todo.isCompleted
                ? AppStrings.statusCompleted
                : AppStrings.statusPending,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: widget.todo.isCompleted
                  ? AppColors.completedTask
                  : AppColors.pendingTask,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeChip({
    required IconData icon,
    required String text,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingSmall,
          vertical: AppDimensions.paddingExtraSmall,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariantDark.withOpacity(0.3),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: AppDimensions.iconExtraSmall,
              color: AppColors.textHintDark,
            ),
            const SizedBox(width: AppDimensions.spaceExtraSmall),
            Text(
              text,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppColors.textHintDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Edit button
        _buildActionButton(
          icon: Icons.edit_outlined,
          onPressed: widget.onEdit,
          tooltip: AppStrings.edit,
          color: AppColors.info,
        ),
        
        const SizedBox(width: AppDimensions.spaceSmall),
        
        // Delete button
        _buildActionButton(
          icon: Icons.delete_outline,
          onPressed: widget.onDelete,
          tooltip: AppStrings.delete,
          color: AppColors.deleteAction,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    required Color color,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingSmall),
            child: Icon(
              icon,
              size: AppDimensions.iconSmall,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
// lib/presentation/screens/edit_todo/edit_todo_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data-access/models/todo_item.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../widgets/common/custom_button.dart';

class EditTodoScreen extends StatefulWidget {
  final TodoItem todo;

  const EditTodoScreen({
    super.key,
    required this.todo,
  });

  @override
  State<EditTodoScreen> createState() => _EditTodoScreenState();
}

class _EditTodoScreenState extends State<EditTodoScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final _titleFocusNode = FocusNode();
  final _descriptionFocusNode = FocusNode();
  
  late Priority _selectedPriority;
  bool _isLoading = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeAnimations();
  }

  void _initializeControllers() {
    _titleController = TextEditingController(text: widget.todo.title);
    _descriptionController = TextEditingController(text: widget.todo.description);
    _selectedPriority = widget.todo.priority;
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _titleFocusNode.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updateTodo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    HapticFeedback.lightImpact();

    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final updatedTodo = widget.todo.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _selectedPriority,
      updatedAt: DateTime.now(),
    );

    Navigator.of(context).pop(updatedTodo);
  }

  void _cancel() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.titleRequired;
    }
    if (value.trim().length < 3) {
      return AppStrings.titleTooShort;
    }
    if (value.trim().length > 100) {
      return AppStrings.titleTooLong;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: _buildBody(),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: const Text(
        AppStrings.editTodo,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
      leading: IconButton(
        onPressed: _cancel,
        icon: const Icon(Icons.close),
        tooltip: AppStrings.cancel,
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFormCard(),
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildPrioritySection(),
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildInfoSection(),
            const SizedBox(height: AppDimensions.spaceExtraLarge),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: AppColors.primary,
                    size: AppDimensions.iconSmall,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSmall),
                Text(
                  'Task Details',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: AppColors.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildTitleField(),
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildDescriptionField(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppStrings.titleLabel} *',
          style: Theme.of(context).textTheme.titleSmall!.copyWith(
            color: AppColors.textPrimaryDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextFormField(
          controller: _titleController,
          focusNode: _titleFocusNode,
          decoration: InputDecoration(
            hintText: AppStrings.titleHint,
            prefixIcon: const Icon(
              Icons.title,
              color: AppColors.primary,
            ),
            filled: true,
            fillColor: AppColors.inputFillDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.borderDark),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.borderDark),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.error),
            ),
          ),
          style: const TextStyle(
            color: AppColors.textPrimaryDark,
            fontSize: 16,
          ),
          validator: _validateTitle,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _descriptionFocusNode.requestFocus(),
          maxLength: 100,
                   buildCounter: (context, {required int currentLength, required bool isFocused, int? maxLength}) {
            return Padding(
              padding: const EdgeInsets.only(top: AppDimensions.spaceSmall),
              child: Text(
                '$currentLength/${maxLength ?? 0}',
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: AppColors.textHintDark,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.descriptionLabel,
          style: Theme.of(context).textTheme.titleSmall!.copyWith(
            color: AppColors.textPrimaryDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextFormField(
          controller: _descriptionController,
          focusNode: _descriptionFocusNode,
          decoration: InputDecoration(
            hintText: AppStrings.descriptionHint,
            prefixIcon: const Icon(
              Icons.description,
              color: AppColors.primary,
            ),
            filled: true,
            fillColor: AppColors.inputFillDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.borderDark),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.borderDark),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            alignLabelWithHint: true,
          ),
          style: const TextStyle(
            color: AppColors.textPrimaryDark,
            fontSize: 16,
          ),
          maxLines: 4,
          textInputAction: TextInputAction.done,
          maxLength: 500,
                   buildCounter: (context, {required int currentLength, required bool isFocused, int? maxLength}) {
            return Padding(
              padding: const EdgeInsets.only(top: AppDimensions.spaceSmall),
              child: Text(
                '$currentLength/${maxLength ?? 0}',
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: AppColors.textHintDark,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPrioritySection() {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(_selectedPriority).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: Icon(
                    Icons.flag,
                    color: _getPriorityColor(_selectedPriority),
                    size: AppDimensions.iconSmall,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSmall),
                Text(
                  'Priority Level',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: AppColors.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMedium),
            _buildPriorityChips(),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityChips() {
    return Wrap(
      spacing: AppDimensions.spaceSmall,
      runSpacing: AppDimensions.spaceSmall,
      children: Priority.values.map((priority) {
        final isSelected = _selectedPriority == priority;
        return FilterChip(
          label: Text(priority.displayName),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) {
              setState(() => _selectedPriority = priority);
              HapticFeedback.selectionClick();
            }
          },
          selectedColor: _getPriorityColor(priority).withOpacity(0.3),
          checkmarkColor: _getPriorityColor(priority),
          backgroundColor: AppColors.surfaceVariantDark.withOpacity(0.3),
          labelStyle: TextStyle(
            color: isSelected 
                ? _getPriorityColor(priority)
                : AppColors.textSecondaryDark,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            side: BorderSide(
              color: isSelected 
                  ? _getPriorityColor(priority)
                  : Colors.transparent,
              width: 1,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoSection() {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: AppColors.info,
                    size: AppDimensions.iconSmall,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSmall),
                Text(
                  AppStrings.taskInfo,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: AppColors.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMedium),
            _buildInfoContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoContent() {
    return Column(
      children: [
        _buildInfoRow(
          icon: Icons.schedule,
          label: 'Created',
          value: widget.todo.createdAt.timeZoneName,
          color: AppColors.info,
        ),
        if (widget.todo.updatedAt != null) ...[
          const SizedBox(height: AppDimensions.spaceSmall),
          _buildInfoRow(
            icon: Icons.edit_calendar,
            label: 'Last Updated',
            value: widget.todo.updatedAt!.timeZoneName,
            color: AppColors.warning,
          ),
        ],
        const SizedBox(height: AppDimensions.spaceSmall),
        _buildInfoRow(
          icon: Icons.tag,
          label: 'Task ID',
          value: '#${widget.todo.id.substring(0, 8).toUpperCase()}',
          color: AppColors.textSecondaryDark,
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        _buildInfoRow(
          icon: widget.todo.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          label: 'Status',
          value: widget.todo.isCompleted ? 'Completed' : 'Pending',
          color: widget.todo.isCompleted ? AppColors.success : AppColors.pendingTask,
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppDimensions.iconSmall,
            color: color,
          ),
          const SizedBox(width: AppDimensions.spaceSmall),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: AppColors.textSecondaryDark,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: CustomButton.outline(
            text: AppStrings.cancel,
            onPressed: _isLoading ? null : _cancel,
            icon: Icons.close,
            size: ButtonSize.large,
          ),
        ),
        const SizedBox(width: AppDimensions.spaceMedium),
        Expanded(
          child: CustomButton.primary(
            text: AppStrings.updateTodo,
            onPressed: _isLoading ? null : _updateTodo,
            icon: Icons.save,
            isLoading: _isLoading,
            size: ButtonSize.large,
          ),
        ),
      ],
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return AppColors.info;
      case Priority.medium:
        return AppColors.warning;
      case Priority.high:
        return AppColors.pendingTask;
      case Priority.urgent:
        return AppColors.error;
    }
  }
}
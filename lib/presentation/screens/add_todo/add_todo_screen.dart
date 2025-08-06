// lib/presentation/screens/add_todo/add_todo_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data-access/models/todo_item.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../widgets/common/custom_button.dart';

class AddTodoScreen extends StatefulWidget {
  const AddTodoScreen({super.key});

  @override
  State<AddTodoScreen> createState() => _AddTodoScreenState();
}

class _AddTodoScreenState extends State<AddTodoScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _titleFocusNode = FocusNode();
  final _descriptionFocusNode = FocusNode();
  
  Priority _selectedPriority = Priority.medium;
  bool _isLoading = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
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

  Future<void> _saveTodo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    HapticFeedback.lightImpact();

    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final newTodo = TodoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _selectedPriority,
      createdAt: DateTime.now(),
    );

    Navigator.of(context).pop(newTodo);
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
        AppStrings.addTodo,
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
            Text(
              'Task Details',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: AppColors.textPrimaryDark,
                fontWeight: FontWeight.bold,
              ),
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
            Text(
              'Priority Level',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: AppColors.textPrimaryDark,
                fontWeight: FontWeight.bold,
              ),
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
            text: AppStrings.saveTodo,
            onPressed: _isLoading ? null : _saveTodo,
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
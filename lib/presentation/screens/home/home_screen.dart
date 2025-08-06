// lib/presentation/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data-access/models/todo_item.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/enums/filter_type.dart';
import '../../widgets/todo/todo_card.dart';
import '../../widgets/common/custom_button.dart';
import '../add_todo/add_todo_screen.dart';
import '../edit_todo/edit_todo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  List<TodoItem> _todos = [];
  List<TodoItem> _filteredTodos = [];
  final TextEditingController _searchController = TextEditingController();
  FilterType _currentFilter = FilterType.all;
  bool _isSearchMode = false;
  
  late AnimationController _fabAnimationController;
  late AnimationController _listAnimationController;
  late Animation<double> _fabAnimation;
  late Animation<Offset> _listAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _searchController.addListener(_filterTodos);
    _addSampleData();
  }

  void _initializeAnimations() {
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.elasticOut,
    ));

    _listAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _listAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _fabAnimationController.forward();
    _listAnimationController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabAnimationController.dispose();
    _listAnimationController.dispose();
    super.dispose();
  }

  void _addSampleData() {
    final sampleTodos = [
      TodoItem(
        id: '1',
        title: 'Complete Flutter Dark Theme Implementation',
        description: 'Implement a professional dark theme with Material 3 design system',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      TodoItem(
        id: '2',
        title: 'Buy Groceries',
        description: 'Milk, Bread, Eggs, Fruits, and Vegetables',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        isCompleted: true,
      ),
      TodoItem(
        id: '3',
        title: 'Review Code Architecture',
        description: 'Review the new clean architecture implementation and provide feedback',
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ];
    
    setState(() {
      _todos.addAll(sampleTodos);
      _filterTodos();
    });
  }

  void _filterTodos() {
    final query = _searchController.text.toLowerCase().trim();
    
    setState(() {
      _filteredTodos = _todos.where((todo) {
        final matchesSearch = query.isEmpty ||
            todo.title.toLowerCase().contains(query) ||
            todo.description.toLowerCase().contains(query);
        
        final matchesFilter = _currentFilter.matchesTodo(todo.isCompleted);
        
        return matchesSearch && matchesFilter;
      }).toList();
      
      // Sort todos: pending first, then by creation date (newest first)
      _filteredTodos.sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return b.createdAt.compareTo(a.createdAt);
      });
    });
  }

  Future<void> _addTodo() async {
    HapticFeedback.lightImpact();
    
    final result = await Navigator.of(context).push<TodoItem>(
      PageRouteBuilder(
        pageBuilder: (context, animation, _) => FadeTransition(
          opacity: animation,
          child: const AddTodoScreen(),
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _todos.add(result);
        _filterTodos();
      });
      
      _showSuccessSnackBar(AppStrings.todoAddedSuccess);
    }
  }

  Future<void> _editTodo(TodoItem todo) async {
    HapticFeedback.lightImpact();
    
    final result = await Navigator.of(context).push<TodoItem>(
      PageRouteBuilder(
        pageBuilder: (context, animation, _) => FadeTransition(
          opacity: animation,
          child: EditTodoScreen(todo: todo),
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        final index = _todos.indexWhere((t) => t.id == todo.id);
        if (index != -1) {
          _todos[index] = result;
          _filterTodos();
        }
      });
      
      _showSuccessSnackBar(AppStrings.todoUpdatedSuccess);
    }
  }

  Future<void> _deleteTodo(TodoItem todo) async {
    HapticFeedback.mediumImpact();
    
    final confirmed = await _showDeleteConfirmationDialog(todo);
    if (confirmed == true && mounted) {
      setState(() {
        _todos.removeWhere((t) => t.id == todo.id);
        _filterTodos();
      });
      
      _showSuccessSnackBar(AppStrings.todoDeletedSuccess);
    }
  }

  Future<bool?> _showDeleteConfirmationDialog(TodoItem todo) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteTodoTitle),
        content: Text('Are you sure you want to delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          CustomButton.danger(
            text: AppStrings.delete,
            size: ButtonSize.small,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }

  void _toggleTodoComplete(TodoItem todo) {
    HapticFeedback.selectionClick();
    
    setState(() {
      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _todos[index] = todo.copyWith(
          isCompleted: !todo.isCompleted,
          updatedAt: DateTime.now(),
        );
        _filterTodos();
      }
    });

    final message = todo.isCompleted
        ? AppStrings.todoUncompletedSuccess
        : AppStrings.todoCompletedSuccess;
    _showSuccessSnackBar(message);
  }

  void _changeFilter(FilterType filter) {
    if (_currentFilter != filter) {
      HapticFeedback.selectionClick();
      setState(() {
        _currentFilter = filter;
        _filterTodos();
      });
    }
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchMode = !_isSearchMode;
      if (!_isSearchMode) {
        _searchController.clear();
      }
    });
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: AppDimensions.spaceSmall),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.surfaceDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        margin: const EdgeInsets.all(AppDimensions.marginMedium),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _todos.where((todo) => todo.isCompleted).length;
    final pendingCount = _todos.length - completedCount;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: SlideTransition(
        position: _listAnimation,
        child: Column(
          children: [
            const SizedBox(height: kToolbarHeight + 20),
            _buildStatsCard(completedCount, pendingCount),
            _buildSearchAndFilter(),
            Expanded(child: _buildTodoList()),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isSearchMode
            ? _buildSearchField()
            : const Text(
                AppStrings.appTitle,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
      ),
      actions: [
        IconButton(
          onPressed: _toggleSearchMode,
          icon: Icon(_isSearchMode ? Icons.close : Icons.search),
          tooltip: _isSearchMode ? 'Close search' : 'Search todos',
        ),
        PopupMenuButton<FilterType>(
          onSelected: _changeFilter,
          icon: const Icon(Icons.filter_list),
          tooltip: AppStrings.filterBy,
          itemBuilder: (context) => FilterType.values.map((filter) {
            return PopupMenuItem(
              value: filter,
              child: Row(
                children: [
                  Icon(
                    _getFilterIcon(filter),
                    color: _currentFilter == filter 
                        ? AppColors.primary 
                        : AppColors.textSecondaryDark,
                    size: AppDimensions.iconSmall,
                  ),
                  const SizedBox(width: AppDimensions.spaceSmall),
                  Text(
                    filter.displayName,
                    style: TextStyle(
                      color: _currentFilter == filter 
                          ? AppColors.primary 
                          : AppColors.textPrimaryDark,
                      fontWeight: _currentFilter == filter 
                          ? FontWeight.w600 
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: AppStrings.searchHint,
        border: InputBorder.none,
        hintStyle: TextStyle(
          color: AppColors.textHintDark.withOpacity(0.7),
        ),
      ),
      style: const TextStyle(
        color: AppColors.textPrimaryDark,
        fontSize: 18,
      ),
    );
  }

  Widget _buildStatsCard(int completedCount, int pendingCount) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.marginMedium),
      child: Card(
        child: Container(
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          ),
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Row(
            children: [
              _buildStatItem(
                title: AppStrings.totalTodos,
                count: _todos.length,
                color: AppColors.info,
                icon: Icons.list_alt,
              ),
              _buildStatDivider(),
              _buildStatItem(
                title: AppStrings.pending,
                count: pendingCount,
                color: AppColors.pendingTask,
                icon: Icons.pending_actions,
              ),
              _buildStatDivider(),
              _buildStatItem(
                title: AppStrings.completed,
                count: completedCount,
                color: AppColors.completedTask,
                icon: Icons.check_circle,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingSmall),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Icon(
              icon,
              color: color,
              size: AppDimensions.iconMedium,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: AppColors.textSecondaryDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 50,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.marginSmall),
      decoration: BoxDecoration(
        color: AppColors.borderDark.withOpacity(0.3),
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
      child: Column(
        children: [
          if (!_isSearchMode) _buildFilterChips(),
          const SizedBox(height: AppDimensions.spaceMedium),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: FilterType.values.map((filter) {
          final isSelected = _currentFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: AppDimensions.spaceSmall),
            child: FilterChip(
              label: Text(filter.displayName),
              selected: isSelected,
              onSelected: (_) => _changeFilter(filter),
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
              backgroundColor: AppColors.surfaceVariantDark.withOpacity(0.3),
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondaryDark,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  width: 1,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTodoList() {
    if (_filteredTodos.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.only(
        bottom: 100, // Space for FAB
      ),
      itemCount: _filteredTodos.length,
      itemBuilder: (context, index) {
        final todo = _filteredTodos[index];
        return AnimatedScale(
          scale: 1.0,
          duration: Duration(milliseconds: 300 + (index * 50)),
          child: TodoCard(
            todo: todo,
            onToggleComplete: () => _toggleTodoComplete(todo),
            onEdit: () => _editTodo(todo),
            onDelete: () => _deleteTodo(todo),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final isEmpty = _todos.isEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariantDark.withOpacity(0.3),
                borderRadius: BorderRadius.circular(AppDimensions.radiusExtraLarge),
              ),
              child: Icon(
                isEmpty ? Icons.add_task : Icons.search_off,
                size: 64,
                color: AppColors.textHintDark,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLarge),
            Text(
              isEmpty ? AppStrings.noTodosMessage : AppStrings.noSearchResults,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: AppColors.textSecondaryDark,
              ),
              textAlign: TextAlign.center,
            ),
            if (isEmpty) ...[
              const SizedBox(height: AppDimensions.spaceLarge),
              CustomButton.primary(
                text: AppStrings.addTodo,
                onPressed: _addTodo,
                icon: Icons.add,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return ScaleTransition(
      scale: _fabAnimation,
      child: FloatingActionButton.extended(
        onPressed: _addTodo,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 4,
        icon: const Icon(Icons.add),
        label: const Text(
          AppStrings.addTodo,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  IconData _getFilterIcon(FilterType filter) {
    switch (filter) {
      case FilterType.all:
        return Icons.list;
      case FilterType.completed:
        return Icons.check_circle;
      case FilterType.pending:
        return Icons.pending;
    }
  }
}
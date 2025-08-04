import 'package:flutter/material.dart';
import '../models/todo_item.dart';
import '../utils/constants.dart';
import '../widgets/todo_card.dart';
import 'add_todo_screen.dart';
import 'edit_todo_screen.dart';

enum FilterType { all, completed, pending }

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TodoItem> _todos = [];
  List<TodoItem> _filteredTodos = [];
  final TextEditingController _searchController = TextEditingController();
  FilterType _currentFilter = FilterType.all;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterTodos);
    _addSampleData(); // Add some sample data for testing
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Add sample data for testing
  void _addSampleData() {
    final sampleTodos = [
      TodoItem(
        id: '1',
        title: 'Complete Flutter Tutorial',
        description: 'Learn Flutter CRUD operations',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      TodoItem(
        id: '2',
        title: 'Buy Groceries',
        description: 'Milk, Bread, Eggs, Fruits',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        isCompleted: true,
      ),
    ];
    
    setState(() {
      _todos.addAll(sampleTodos);
      _filterTodos();
    });
  }

  void _filterTodos() {
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredTodos = _todos.where((todo) {
        final matchesSearch = todo.title.toLowerCase().contains(query) ||
            todo.description.toLowerCase().contains(query);
        
        final matchesFilter = switch (_currentFilter) {
          FilterType.all => true,
          FilterType.completed => todo.isCompleted,
          FilterType.pending => !todo.isCompleted,
        };
        
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  void _addTodo() async {
    final result = await Navigator.of(context).push<TodoItem>(
      MaterialPageRoute(
        builder: (context) => const AddTodoScreen(),
      ),
    );

    if (result != null) {
      setState(() {
        _todos.add(result);
        _filterTodos();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Todo added successfully!'),
          backgroundColor: AppConstants.completedColor,
        ),
      );
    }
  }

  void _editTodo(TodoItem todo) async {
    final result = await Navigator.of(context).push<TodoItem>(
      MaterialPageRoute(
        builder: (context) => EditTodoScreen(todo: todo),
      ),
    );

    if (result != null) {
      setState(() {
        final index = _todos.indexWhere((t) => t.id == todo.id);
        if (index != -1) {
          _todos[index] = result;
          _filterTodos();
        }
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Todo updated successfully!'),
          backgroundColor: AppConstants.primaryColor,
        ),
      );
    }
  }

  void _deleteTodo(TodoItem todo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Todo'),
        content: Text('Are you sure you want to delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _todos.removeWhere((t) => t.id == todo.id);
                _filterTodos();
              });
              
              Navigator.of(context).pop();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Todo deleted successfully!'),
                  backgroundColor: AppConstants.deleteColor,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.deleteColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _toggleTodoComplete(TodoItem todo) {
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
  }

  void _changeFilter(FilterType filter) {
    setState(() {
      _currentFilter = filter;
      _filterTodos();
    });
  }

  String _getFilterText(FilterType filter) {
    return switch (filter) {
      FilterType.all => AppConstants.allFilter,
      FilterType.completed => AppConstants.completedFilter,
      FilterType.pending => AppConstants.pendingFilter,
    };
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _todos.where((todo) => todo.isCompleted).length;
    final pendingCount = _todos.length - completedCount;

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(AppConstants.appTitle),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<FilterType>(
            onSelected: _changeFilter,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: FilterType.all,
                child: Row(
                  children: [
                    Icon(
                      Icons.list,
                      color: _currentFilter == FilterType.all 
                          ? AppConstants.primaryColor 
                          : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(_getFilterText(FilterType.all)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: FilterType.pending,
                child: Row(
                  children: [
                    Icon(
                      Icons.pending,
                      color: _currentFilter == FilterType.pending 
                          ? AppConstants.primaryColor 
                          : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(_getFilterText(FilterType.pending)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: FilterType.completed,
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: _currentFilter == FilterType.completed 
                          ? AppConstants.completedColor 
                          : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(_getFilterText(FilterType.completed)),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics Card
          Container(
            margin: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            _todos.length.toString(),
                            style: AppConstants.headingStyle.copyWith(
                              color: AppConstants.primaryColor,
                            ),
                          ),
                          const Text('Total', style: AppConstants.subtitleStyle),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            pendingCount.toString(),
                            style: AppConstants.headingStyle.copyWith(
                              color: AppConstants.primaryColor,
                            ),
                          ),
                          const Text('Pending', style: AppConstants.subtitleStyle),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            completedCount.toString(),
                            style: AppConstants.headingStyle.copyWith(
                              color: AppConstants.completedColor,
                            ),
                          ),
                          const Text('Completed', style: AppConstants.subtitleStyle),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppConstants.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
            ),
            child: Row(
              children: FilterType.values.map((filter) {
                final isSelected = _currentFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: AppConstants.smallPadding),
                  child: FilterChip(
                    label: Text(_getFilterText(filter)),
                    selected: isSelected,
                    onSelected: (_) => _changeFilter(filter),
                    selectedColor: AppConstants.primaryColor.withOpacity(0.2),
                    checkmarkColor: AppConstants.primaryColor,
                  ),
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // Todo List
          Expanded(
            child: _filteredTodos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _todos.isEmpty ? Icons.add_task : Icons.search_off,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: AppConstants.defaultPadding),
                        Text(
                          _todos.isEmpty 
                              ? AppConstants.noTodosMessage
                              : 'No todos match your search',
                          style: AppConstants.subtitleStyle,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = _filteredTodos[index];
                      return TodoCard(
                        todo: todo,
                        onToggleComplete: () => _toggleTodoComplete(todo),
                        onEdit: () => _editTodo(todo),
                        onDelete: () => _deleteTodo(todo),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTodo,
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
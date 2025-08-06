// lib/core/constants/app_strings.dart
class AppStrings {
  // App
  static const String appTitle = 'Todo Master';
  static const String appVersion = '1.0.0';
  
  // Navigation
  static const String home = 'Home';
  static const String settings = 'Settings';
  static const String about = 'About';
  
  // Todo Actions
  static const String addTodo = 'Add Todo';
  static const String editTodo = 'Edit Todo';
  static const String deleteTodo = 'Delete Todo';
  static const String saveTodo = 'Save';
  static const String updateTodo = 'Update';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String confirm = 'Confirm';
  
  // Form Fields
  static const String titleLabel = 'Title';
  static const String titleHint = 'Enter todo title';
  static const String descriptionLabel = 'Description';
  static const String descriptionHint = 'Enter todo description (optional)';
  static const String searchHint = 'Search todos...';
  
  // Validation Messages
  static const String titleRequired = 'Please enter a title';
  static const String titleTooShort = 'Title must be at least 3 characters';
  static const String titleTooLong = 'Title cannot exceed 100 characters';
  
  // Filters
  static const String allTodos = 'All';
  static const String completedTodos = 'Completed';
  static const String pendingTodos = 'Pending';
  static const String filterBy = 'Filter by';
  
  // Statistics
  static const String totalTodos = 'Total';
  static const String completed = 'Completed';
  static const String pending = 'Pending';
  static const String todayTasks = 'Today';
  
  // Messages
  static const String noTodosFound = 'No todos found';
  static const String noTodosMessage = 'No todos yet.\nTap + to create your first todo!';
  static const String noSearchResults = 'No todos match your search';
  static const String todoAddedSuccess = 'Todo added successfully!';
  static const String todoUpdatedSuccess = 'Todo updated successfully!';
  static const String todoDeletedSuccess = 'Todo deleted successfully!';
  static const String todoCompletedSuccess = 'Todo marked as completed!';
  static const String todoUncompletedSuccess = 'Todo marked as pending!';
  
  // Dialog Messages
  static const String deleteTodoTitle = 'Delete Todo';
  static const String deleteTodoMessage = 'Are you sure you want to delete this todo?';
  static const String deleteMultipleTodosTitle = 'Delete Multiple Todos';
  static const String deleteMultipleTodosMessage = 'Are you sure you want to delete selected todos?';
  
  // Date & Time
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String tomorrow = 'Tomorrow';
  static const String createdAt = 'Created';
  static const String updatedAt = 'Updated';
  static const String lastModified = 'Last modified';
  
  // Status
  static const String statusCompleted = 'Completed';
  static const String statusPending = 'Pending';
  static const String taskInfo = 'Task Information';
  
  // Actions
  static const String markAsCompleted = 'Mark as completed';
  static const String markAsPending = 'Mark as pending';
  static const String edit = 'Edit';
  static const String share = 'Share';
  static const String duplicate = 'Duplicate';
  
  // Accessibility
  static const String todoItemAccessibility = 'Todo item';
  static const String completeTodoAccessibility = 'Mark todo as complete';
  static const String editTodoAccessibility = 'Edit todo';
  static const String deleteTodoAccessibility = 'Delete todo';
  static const String addTodoAccessibility = 'Add new todo';
  static const String searchTodoAccessibility = 'Search todos';
  static const String filterTodoAccessibility = 'Filter todos';
  
  // Errors
  static const String generalError = 'Something went wrong. Please try again.';
  static const String networkError = 'Network error. Please check your connection.';
  static const String validationError = 'Please check your input and try again.';
}
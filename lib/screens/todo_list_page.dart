import 'package:flutter/material.dart';
import '../models/todo_item.dart';
import '../widgets/sidebar.dart';
import '../widgets/todo_card.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/edit_todo_dialog.dart';
import '../services/todo_service.dart';  // ← Tambah
import '../services/auth_service.dart';  // ← Tambah
import 'login_page.dart';  // ← Tambah

class TodoListPage extends StatefulWidget {
  const TodoListPage({Key? key}) : super(key: key);

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  final List<TodoItem> _todos = [];
  final TextEditingController _searchController = TextEditingController();
  final TodoService _todoService = TodoService();  // ← Tambah
  final AuthService _authService = AuthService();  // ← Tambah

  String _selectedCategory = 'All';
  String _selectedFilter = 'All';
  bool _isLoading = false;  // ← Tambah

  @override
  void initState() {
    super.initState();
    _loadTodos();  // ← Ganti dari _addSampleTasks()
  }

  // ← Tambah method ini
  Future<void> _loadTodos() async {
    setState(() => _isLoading = true);
    try {
      final todos = await _todoService.getTodos(
        category: _selectedCategory,
        status: _selectedFilter,
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
      );
      setState(() {
        _todos.clear();
        _todos.addAll(todos);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}')),
        );
      }
    }
  }

  // ← Update method ini
  Future<void> _addTodo(String title, String category, String priority, DateTime? dueDate, String? description) async {
    try {
      final todo = await _todoService.createTodo(
        title: title,
        description: description,
        category: category,
        priority: priority,
        dueDate: dueDate,
      );
      setState(() => _todos.insert(0, todo));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}')),
        );
      }
    }
  }

  // ← Update method ini
  Future<void> _toggleTodo(String id) async {
    try {
      final updatedTodo = await _todoService.toggleTodo(id);
      setState(() {
        final index = _todos.indexWhere((todo) => todo.id == id);
        if (index != -1) {
          _todos[index] = updatedTodo;
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}')),
        );
      }
    }
  }

  // ← Update method ini
  Future<void> _deleteTodo(String id) async {
    try {
      await _todoService.deleteTodo(id);
      setState(() {
        _todos.removeWhere((todo) => todo.id == id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}')),
        );
      }
    }
  }

  void _editTodo(TodoItem todo) {
    showDialog(
      context: context,
      builder: (context) => EditTodoDialog(
        todo: todo,
        onSave: (updatedTodo) async {
          try {
            final updated = await _todoService.updateTodo(
              id: updatedTodo.id,
              title: updatedTodo.title,
              description: updatedTodo.description,
              category: updatedTodo.category,
              priority: updatedTodo.priority,
              dueDate: updatedTodo.dueDate,
            );
            setState(() {
              final index = _todos.indexWhere((t) => t.id == todo.id);
              if (index != -1) {
                _todos[index] = updated;
              }
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Task updated successfully')),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}')),
              );
            }
          }
        },
      ),
    );
  }

  void _showAddTaskDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AddTaskDialog(
        isDark: isDark,
        onAdd: _addTodo,
      ),
    );
  }

  // ← Tambah method logout
  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  List<TodoItem> get _filteredTodos {
    return _todos; // Filtering sudah dilakukan di backend
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;

    return Scaffold(
      drawer: !isDesktop
          ? Drawer(
              backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
              child: AppSidebar(
                isDark: isDark,
                todos: _todos,
                selectedCategory: _selectedCategory,
                selectedFilter: _selectedFilter,
                onCategorySelected: (category) {
                  setState(() => _selectedCategory = category);
                  _loadTodos();  // ← Reload saat filter berubah
                },
                onFilterSelected: (filter) {
                  setState(() => _selectedFilter = filter);
                  _loadTodos();  // ← Reload saat filter berubah
                },
              ),
            )
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (isDesktop)
              AppSidebar(
                isDark: isDark,
                todos: _todos,
                selectedCategory: _selectedCategory,
                selectedFilter: _selectedFilter,
                onCategorySelected: (category) {
                  setState(() => _selectedCategory = category);
                  _loadTodos();
                },
                onFilterSelected: (filter) {
                  setState(() => _selectedFilter = filter);
                  _loadTodos();
                },
              ),
            Expanded(
              child: Column(
                children: [
                  _buildHeader(isDark, isDesktop),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _buildContent(isDark),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton.extended(
              onPressed: () => _showAddTaskDialog(isDark),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Task'),
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              elevation: 2,
            )
          : null,
    );
  }

  Widget _buildHeader(bool isDark, bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121212) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!isDesktop)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Builder(
                    builder: (context) => IconButton(
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      icon: Icon(
                        Icons.menu_rounded,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                        size: 24,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor:
                            isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB),
                        padding: const EdgeInsets.all(12),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedCategory == 'All' ? 'All Tasks' : _selectedCategory,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_filteredTodos.length} task${_filteredTodos.length != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (isDesktop)
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showAddTaskDialog(isDark),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('New Task'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded),
                      tooltip: 'Logout',
                      style: IconButton.styleFrom(
                        backgroundColor: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadTodos(),  // ← Reload saat search
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                hintStyle: TextStyle(
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white : const Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isDark) {
    final filtered = _filteredTodos;

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 64,
                color: isDark ? Colors.grey[700] : Colors.grey[300],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No tasks found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Try a different search term'
                  : 'Create a new task to get started',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[600] : Colors.grey[400],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(  // ← Tambah pull to refresh
      onRefresh: _loadTodos,
      child: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: filtered.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final todo = filtered[index];
          return TodoCard(
            todo: todo,
            onToggle: () => _toggleTodo(todo.id),
            onDelete: () => _deleteTodo(todo.id),
            onEdit: () => _editTodo(todo),
            isDark: isDark,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
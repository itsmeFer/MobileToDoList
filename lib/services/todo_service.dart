import '../models/todo_item.dart';
import 'api_service.dart';

class TodoService {
  final ApiService _api = ApiService();

  Future<List<TodoItem>> getTodos({
    String? category,
    String? status,
    String? priority,
    String? search,
  }) async {
    String endpoint = '/todos?';
    
    if (category != null && category != 'All') {
      endpoint += 'category=$category&';
    }
    if (status != null) {
      endpoint += 'status=$status&';
    }
    if (priority != null) {
      endpoint += 'priority=$priority&';
    }
    if (search != null && search.isNotEmpty) {
      endpoint += 'search=$search&';
    }

    final response = await _api.get(endpoint);
    
    if (response['success']) {
      final List<dynamic> data = response['data'];
      return data.map((json) => TodoItem.fromJson(json)).toList();
    }
    
    throw Exception('Failed to load todos');
  }

  Future<TodoItem> createTodo({
    required String title,
    String? description,
    required String category,
    required String priority,
    DateTime? dueDate,
  }) async {
    final response = await _api.post('/todos', {
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'due_date': dueDate?.toIso8601String(),
    });

    if (response['success']) {
      return TodoItem.fromJson(response['data']);
    }

    throw Exception('Failed to create todo');
  }

  Future<TodoItem> updateTodo({
    required String id,
    String? title,
    String? description,
    String? category,
    String? priority,
    bool? isCompleted,
    DateTime? dueDate,
  }) async {
    final body = <String, dynamic>{};
    
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (category != null) body['category'] = category;
    if (priority != null) body['priority'] = priority;
    if (isCompleted != null) body['is_completed'] = isCompleted;
    if (dueDate != null) body['due_date'] = dueDate.toIso8601String();

    final response = await _api.put('/todos/$id', body);

    if (response['success']) {
      return TodoItem.fromJson(response['data']);
    }

    throw Exception('Failed to update todo');
  }

  Future<TodoItem> toggleTodo(String id) async {
    final response = await _api.patch('/todos/$id/toggle');

    if (response['success']) {
      return TodoItem.fromJson(response['data']);
    }

    throw Exception('Failed to toggle todo');
  }

  Future<void> deleteTodo(String id) async {
    final response = await _api.delete('/todos/$id');

    if (!response['success']) {
      throw Exception('Failed to delete todo');
    }
  }

  Future<Map<String, dynamic>> getStatistics() async {
    final response = await _api.get('/todos/statistics');

    if (response['success']) {
      return response['data'];
    }

    throw Exception('Failed to load statistics');
  }
}
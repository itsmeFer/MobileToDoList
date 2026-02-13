import '../models/secure_note.dart';
import 'api_service.dart';

class SecureNoteService {
  final ApiService _api = ApiService();

  Future<List<SecureNote>> getNotes({String? type, bool? favorite}) async {
    String endpoint = '/secure-notes?';
    
    if (type != null && type != 'all') {
      endpoint += 'type=$type&';
    }
    if (favorite != null && favorite) {
      endpoint += 'favorite=true&';
    }

    final response = await _api.get(endpoint);
    
    if (response['success']) {
      final List<dynamic> data = response['data'];
      return data.map((json) => SecureNote.fromJson(json)).toList();
    }
    
    throw Exception('Failed to load notes');
  }

  Future<SecureNote> createNote({
    required String title,
    required String content,
    required String type,
    String? icon,
    bool? isFavorite,
  }) async {
    final response = await _api.post('/secure-notes', {
      'title': title,
      'content': content,
      'type': type,
      'icon': icon,
      'is_favorite': isFavorite ?? false,
    });

    if (response['success']) {
      return SecureNote.fromJson(response['data']);
    }

    throw Exception('Failed to create note');
  }

  Future<SecureNote> getNote(String id) async {
    final response = await _api.get('/secure-notes/$id');
    
    if (response['success']) {
      return SecureNote.fromJson(response['data']);
    }
    
    throw Exception('Failed to load note');
  }

  Future<SecureNote> updateNote({
    required String id,
    String? title,
    String? content,
    String? type,
    String? icon,
    bool? isFavorite,
  }) async {
    final body = <String, dynamic>{};
    
    if (title != null) body['title'] = title;
    if (content != null) body['content'] = content;
    if (type != null) body['type'] = type;
    if (icon != null) body['icon'] = icon;
    if (isFavorite != null) body['is_favorite'] = isFavorite;

    final response = await _api.put('/secure-notes/$id', body);

    if (response['success']) {
      return SecureNote.fromJson(response['data']);
    }

    throw Exception('Failed to update note');
  }

  Future<void> deleteNote(String id) async {
    final response = await _api.delete('/secure-notes/$id');

    if (!response['success']) {
      throw Exception('Failed to delete note');
    }
  }

  Future<SecureNote> toggleFavorite(String id) async {
    final response = await _api.patch('/secure-notes/$id/favorite');

    if (response['success']) {
      final noteResponse = await _api.get('/secure-notes/$id');
      return SecureNote.fromJson(noteResponse['data']);
    }

    throw Exception('Failed to toggle favorite');
  }
}
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();

  Future<Map<String, dynamic>> register({
    required String name,
    required String username, // ← TAMBAH INI
    required String email,
    required String password,
  }) async {
    final response = await _api.post('/register', {
      'name': name,
      'username': username, // ← TAMBAH INI
      'email': email,
      'password': password,
      'password_confirmation': password,
    });

    if (response['success']) {
      final data = response['data'];
      await _storage.saveToken(data['token']);
      await _storage.saveUser(
        id: data['user']['id'].toString(),
        name: data['user']['name'],
        email: data['user']['email'],
        username: data['user']['username'], // ← TAMBAH INI
      );
      
      print('✅ Register successful, token saved');
    }

    return response;
  }

  Future<Map<String, dynamic>> login({
    required String login, // ← UBAH dari 'email' jadi 'login'
    required String password,
  }) async {
    final response = await _api.post('/login', {
      'login': login, // ← UBAH key-nya jadi 'login'
      'password': password,
    });

    if (response['success']) {
      final data = response['data'];
      await _storage.saveToken(data['token']);
      await _storage.saveUser(
        id: data['user']['id'].toString(),
        name: data['user']['name'],
        email: data['user']['email'],
        username: data['user']['username'], // ← TAMBAH INI
      );
      
      print('✅ Login successful, token saved');
    }

    return response;
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout', {});
    } catch (e) {
      // Continue even if API call fails
    } finally {
      await _storage.clearAll();
      print('🗑️ Logged out, token cleared');
    }
  }

  Future<bool> isLoggedIn() async {
    return await _storage.isLoggedIn();
  }
}
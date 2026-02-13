import 'api_service.dart';

class SecurePinService {
  final ApiService _api = ApiService();

  Future<bool> hasPin() async {
    try {
      final response = await _api.get('/secure-pin/check');
      if (response['success']) {
        return response['data']['has_pin'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> setPin(String pin, String password) async {
    final response = await _api.post('/secure-pin/set', {
      'pin': pin,
      'current_password': password,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to set PIN');
    }
  }

  Future<bool> verifyPin(String pin) async {
    try {
      final response = await _api.post('/secure-pin/verify', {
        'pin': pin,
      });
      return response['success'] ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<void> resetPin(String password) async {
    final response = await _api.post('/secure-pin/reset', {
      'current_password': password,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to reset PIN');
    }
  }

  Future<void> changePin(String currentPin, String newPin) async {
    final response = await _api.post('/secure-pin/change', {
      'current_pin': currentPin,
      'new_pin': newPin,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to change PIN');
    }
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.5:8000/api';
  
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      
      // 🔍 DEBUG
      print('=== API GET ===');
      print('URL: $baseUrl$endpoint');
      print('Has Auth: ${headers.containsKey('Authorization')}');
      
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      
      print('Status: ${response.statusCode}');
      print('===============\n');
      
      return _handleResponse(response);
    } catch (e) {
      print('❌ GET Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final headers = await _getHeaders();
      
      // 🔍 DEBUG
      print('=== API POST ===');
      print('URL: $baseUrl$endpoint');
      print('Has Auth: ${headers.containsKey('Authorization')}');
      print('Body: ${jsonEncode(body)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );
      
      print('Status: ${response.statusCode}');
      print('Response: ${response.body}');
      print('================\n');
      
      return _handleResponse(response, endpoint: endpoint);
    } catch (e) {
      print('❌ POST Error: $e');
      // ✅ Re-throw error as-is, jangan tambah prefix
      rethrow;
    }
  }

  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
        body: jsonEncode(body),
      );
      return _handleResponse(response, endpoint: endpoint);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> patch(String endpoint) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
      );
      return _handleResponse(response, endpoint: endpoint);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
      );
      return _handleResponse(response, endpoint: endpoint);
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response, {String? endpoint}) {
    // Success responses (200-299)
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    
    // Parse error body
    final body = jsonDecode(response.body);
    final errorMessage = body['message'] ?? 'Something went wrong';
    
    // 401 Unauthorized
    if (response.statusCode == 401) {
      // ✅ PERBAIKAN: Jangan throw "Unauthorized" untuk endpoint secure-pin
      // karena ini error validasi password, bukan auth token expired
      if (endpoint != null && endpoint.contains('secure-pin')) {
        // Untuk secure-pin endpoints, lempar error message dari backend
        throw Exception(errorMessage);
      }
      
      // Untuk endpoint lain, berarti token invalid/expired
      throw Exception('Unauthorized - Please login again');
    }
    
    // 422 Validation Error
    if (response.statusCode == 422) {
      // Return validation errors
      if (body['errors'] != null) {
        final errors = body['errors'] as Map<String, dynamic>;
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          throw Exception(firstError[0]);
        }
      }
      throw Exception(errorMessage);
    }
    
    // Other errors
    throw Exception(errorMessage);
  }
}
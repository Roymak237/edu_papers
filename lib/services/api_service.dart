import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/paper.dart';
import '../models/message.dart';

class ApiService {
  // Using localhost for local development
  // For physical devices, use your computer's IP address instead
  static const String baseUrl = 'http://localhost:3000/api';

  // Test connection endpoint
  Future<Map<String, dynamic>> testConnection() async {
    final response = await http.get(Uri.parse('$baseUrl/test'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to test connection: ${response.body}');
    }
  }

  // Test backend connection and log response
  static Future<Map<String, dynamic>?> testBackendConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/test'),
        headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // Auth endpoints
  Future<Map<String, dynamic>> login(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'
      },
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> register(String username, String email, String password, bool isAdmin) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'
      },
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'isAdmin': isAdmin,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to register: ${response.body}');
    }
  }

  Future<List<User>> getUsers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/users'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  // Papers endpoints
  Future<List<Paper>> getPapers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/papers'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Paper.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load papers');
    }
  }

  Future<Paper> uploadPaper(Map<String, dynamic> paperData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/papers'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'
      },
      body: jsonEncode(paperData),
    );

    if (response.statusCode == 201) {
      return Paper.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to upload paper');
    }
  }

  Future<void> updatePaperStatus(String paperId, String status, {String? rejectionReason}) async {
    final response = await http.put(
      Uri.parse('$baseUrl/papers/$paperId/status'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'
      },
      body: jsonEncode({
        'status': status,
        'rejectionReason': rejectionReason,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update paper status');
    }
  }

  Future<List<Paper>> getPendingPapers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/papers/admin/pending'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Paper.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load pending papers');
    }
  }

  // AI endpoints
  Future<List<Message>> sendMessage(String content) async {
    final response = await http.post(
      Uri.parse('$baseUrl/ai/chat'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'
      },
      body: jsonEncode({'content': content}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> messagesData = data['messages'];
      return messagesData.map((json) => Message.fromJson(json)).toList();
    } else {
      throw Exception('Failed to send message');
    }
  }

  Future<List<Message>> getMessages() async {
    final response = await http.get(
      Uri.parse('$baseUrl/ai/messages'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Message.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  Future<void> clearMessages() async {
    final response = await http.delete(
      Uri.parse('$baseUrl/ai/messages'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to clear messages');
    }
  }
}

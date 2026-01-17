import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/paper.dart';
import '../models/message.dart';

const String _tag = 'ApiService';

class ApiService {
  // Using localhost for local development
  // For physical devices, use your computer's IP address instead
  static const String baseUrl = 'http://109.199.120.38:3000/api';

  // Test connection endpoint
  Future<Map<String, dynamic>> testConnection() async {
    print('[$_tag] testConnection: Starting connection test');
    final response = await http.get(Uri.parse('$baseUrl/test'));

    if (response.statusCode == 200) {
      print('[$_tag] testConnection: Success - Status ${response.statusCode}');
      return jsonDecode(response.body);
    } else {
      print('[$_tag] testConnection: Failed - Status ${response.statusCode}, Body: ${response.body}');
      throw Exception('Failed to test connection: ${response.body}');
    }
  }

  // Test backend connection and log response
  static Future<Map<String, dynamic>?> testBackendConnection() async {
    print('[$_tag] testBackendConnection: Starting backend connection test');
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/test'),
        headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[$_tag] testBackendConnection: Success - $data');
        return data;
      } else {
        print('[$_tag] testBackendConnection: Failed - Status ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('[$_tag] testBackendConnection: Exception - $e');
      return null;
    }
  }

  // Auth endpoints
  Future<Map<String, dynamic>> login(String username, String email, String password) async {
    print('[$_tag] login: Attempting login for user: $username, email: $email');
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
      print('[$_tag] login: Success - Status ${response.statusCode}');
      return jsonDecode(response.body);
    } else {
      print('[$_tag] login: Failed - Status ${response.statusCode}, Body: ${response.body}');
      throw Exception('Failed to login: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> register(String username, String email, String password, bool isAdmin) async {
    print('[$_tag] register: Attempting registration for user: $username, email: $email, isAdmin: $isAdmin');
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
      print('[$_tag] register: Success - Status ${response.statusCode}');
      return jsonDecode(response.body);
    } else {
      print('[$_tag] register: Failed - Status ${response.statusCode}, Body: ${response.body}');
      throw Exception('Failed to register: ${response.body}');
    }
  }

  Future<List<User>> getUsers() async {
    print('[$_tag] getUsers: Fetching users list');
    final response = await http.get(
      Uri.parse('$baseUrl/auth/users'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print('[$_tag] getUsers: Success - Loaded ${data.length} users');
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      print('[$_tag] getUsers: Failed - Status ${response.statusCode}');
      throw Exception('Failed to load users');
    }
  }

  // Papers endpoints
  Future<List<Paper>> getPapers() async {
    print('[$_tag] getPapers: Fetching papers list');
    final response = await http.get(
      Uri.parse('$baseUrl/papers'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print('[$_tag] getPapers: Success - Loaded ${data.length} papers');
      return data.map((json) => Paper.fromJson(json)).toList();
    } else {
      print('[$_tag] getPapers: Failed - Status ${response.statusCode}');
      throw Exception('Failed to load papers');
    }
  }

  Future<Paper> uploadPaper(Map<String, dynamic> paperData) async {
    print('[$_tag] uploadPaper: Uploading paper with title: ${paperData['title']}');
    final response = await http.post(
      Uri.parse('$baseUrl/papers'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'
      },
      body: jsonEncode(paperData),
    );

    if (response.statusCode == 201) {
      print('[$_tag] uploadPaper: Success - Status ${response.statusCode}');
      return Paper.fromJson(jsonDecode(response.body));
    } else {
      print('[$_tag] uploadPaper: Failed - Status ${response.statusCode}, Body: ${response.body}');
      throw Exception('Failed to upload paper');
    }
  }

  Future<void> updatePaperStatus(String paperId, String status, {String? rejectionReason}) async {
    print('[$_tag] updatePaperStatus: Updating paper $paperId to status: $status');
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
      print('[$_tag] updatePaperStatus: Failed - Status ${response.statusCode}');
      throw Exception('Failed to update paper status');
    } else {
      print('[$_tag] updatePaperStatus: Success - Status ${response.statusCode}');
    }
  }

  Future<List<Paper>> getPendingPapers() async {
    print('[$_tag] getPendingPapers: Fetching pending papers');
    final response = await http.get(
      Uri.parse('$baseUrl/papers/admin/pending'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print('[$_tag] getPendingPapers: Success - Loaded ${data.length} pending papers');
      return data.map((json) => Paper.fromJson(json)).toList();
    } else {
      print('[$_tag] getPendingPapers: Failed - Status ${response.statusCode}');
      throw Exception('Failed to load pending papers');
    }
  }

  // AI endpoints
  Future<List<Message>> sendMessage(String content) async {
    print('[$_tag] sendMessage: Sending message with content length: ${content.length}');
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
      print('[$_tag] sendMessage: Success - Received ${messagesData.length} messages');
      return messagesData.map((json) => Message.fromJson(json)).toList();
    } else {
      print('[$_tag] sendMessage: Failed - Status ${response.statusCode}');
      throw Exception('Failed to send message');
    }
  }

  Future<List<Message>> getMessages() async {
    print('[$_tag] getMessages: Fetching messages');
    final response = await http.get(
      Uri.parse('$baseUrl/ai/messages'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      print('[$_tag] getMessages: Success - Loaded ${data.length} messages');
      return data.map((json) => Message.fromJson(json)).toList();
    } else {
      print('[$_tag] getMessages: Failed - Status ${response.statusCode}');
      throw Exception('Failed to load messages');
    }
  }

  Future<void> clearMessages() async {
    print('[$_tag] clearMessages: Clearing all messages');
    final response = await http.delete(
      Uri.parse('$baseUrl/ai/messages'),
      headers: {'x-api-key': '8af2687411ea8fc903071f2cce9e30f6e0c04a51e5fc445fb6763028c838905e'},
    );

    if (response.statusCode != 200) {
      print('[$_tag] clearMessages: Failed - Status ${response.statusCode}');
      throw Exception('Failed to clear messages');
    } else {
      print('[$_tag] clearMessages: Success - Status ${response.statusCode}');
    }
  }
}

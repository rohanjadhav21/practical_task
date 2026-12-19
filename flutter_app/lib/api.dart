import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

// Android emulator uses 10.0.2.2 to reach your computer.
// For a real phone, replace this with your computer's Wi-Fi IP.
const String baseUrl = 'http://10.0.2.2:5000/api';

class Api {
  static const storage = FlutterSecureStorage();

  static Future<String?> getToken() => storage.read(key: 'token');

  static Future<Map<String, String>> headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}));
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      await storage.write(key: 'token', value: data['token']);
    }
    return data;
  }

  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final response = await http.post(Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}));
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getTasks({String search = '', String status = 'all', String priority = ''}) async {
    final uri = Uri.parse('$baseUrl/tasks').replace(queryParameters: {
      if (search.isNotEmpty) 'search': search,
      'status': status,
      if (priority.isNotEmpty) 'priority': priority,
    });
    final response = await http.get(uri, headers: await headers());
    if (response.statusCode != 200) throw Exception('Could not load tasks');
    return jsonDecode(response.body);
  }

  static Future<void> saveTask(Map<String, dynamic> task, {String? id}) async {
    final response = id == null
      ? await http.post(Uri.parse('$baseUrl/tasks'), headers: await headers(), body: jsonEncode(task))
      : await http.put(Uri.parse('$baseUrl/tasks/$id'), headers: await headers(), body: jsonEncode(task));
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(jsonDecode(response.body)['message'] ?? 'Could not save task');
    }
  }

  static Future<void> setCompleted(String id, bool completed) async {
    final response = await http.patch(Uri.parse('$baseUrl/tasks/$id/status'),
      headers: await headers(), body: jsonEncode({'completed': completed}));
    if (response.statusCode != 200) throw Exception('Could not update task');
  }

  static Future<void> deleteTask(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/tasks/$id'), headers: await headers());
    if (response.statusCode != 200) throw Exception('Could not delete task');
  }

  static Future<Map<String, dynamic>> profile() async {
    final response = await http.get(Uri.parse('$baseUrl/profile'), headers: await headers());
    if (response.statusCode != 200) throw Exception('Could not load profile');
    return jsonDecode(response.body);
  }

  static Future<void> updateProfile(String name, String email) async {
    final response = await http.put(Uri.parse('$baseUrl/profile'), headers: await headers(),
      body: jsonEncode({'name': name, 'email': email}));
    if (response.statusCode != 200) throw Exception(jsonDecode(response.body)['message']);
  }

  static Future<void> changePassword(String oldPassword, String newPassword) async {
    final response = await http.patch(Uri.parse('$baseUrl/password'), headers: await headers(),
      body: jsonEncode({'oldPassword': oldPassword, 'newPassword': newPassword}));
    if (response.statusCode != 200) throw Exception(jsonDecode(response.body)['message']);
  }

  static Future<void> logout() => storage.delete(key: 'token');
}

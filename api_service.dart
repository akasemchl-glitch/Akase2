
import 'dart:convert';
import 'dart:io';

import '../models/todo.dart';

class ApiService {
  static const String baseUrl =
      'https://jsonplaceholder.typicode.com';

  // GET REQUEST
  static Future<List<Todo>> getTodos() async {
    final client = HttpClient();

    try {
      final request = await client.getUrl(
        Uri.parse('$baseUrl/todos'),
      );

      final response = await request.close();

      if (response.statusCode != 200) {
        throw Exception('Failed to load todos');
      }

      final responseData =
          await response.transform(utf8.decoder).join();

      final List<dynamic> jsonData = jsonDecode(responseData);

      return jsonData
          .map((json) => Todo.fromJson(json))
          .toList();
    } finally {
      client.close();
    }
  }

  // POST REQUEST
  static Future<Todo> addTodo(String title) async {
    final client = HttpClient();

    try {
      final request = await client.postUrl(
        Uri.parse('$baseUrl/todos'),
      );

      request.headers.contentType = ContentType.json;

      request.write(
        jsonEncode({
          'title': title,
          'completed': false,
          'userId': 1,
        }),
      );

      final response = await request.close();

      if (response.statusCode != 201) {
        throw Exception('Failed to create todo');
      }

      final responseData =
          await response.transform(utf8.decoder).join();

      final jsonData = jsonDecode(responseData);

      return Todo.fromJson(jsonData);
    } finally {
      client.close();
    }
  }
}

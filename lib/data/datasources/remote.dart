import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class TaskRemoteDatasource {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  final http.Client _client;

  TaskRemoteDatasource({http.Client? client})
      : _client = client ?? http.Client();

  Future<List<TaskModel>> fetchTodos() async {
    final uri = Uri.parse('$_baseUrl/todos?_limit=5');
    final response = await _client
        .get(uri, headers: {'Content-Type': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList
          .map((json) => TaskModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
          'Failed to fetch tasks. Status: ${response.statusCode}');
    }
  }
}
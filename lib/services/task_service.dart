import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
class TaskService {
  static const _storageKey = 'tasks';

  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveAll(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<List<Task>> addTask(List<Task> current, Task task) async {
    final withId = task.copyWith();
    final newTask = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: withId.title,
      description: withId.description,
      dueDate: withId.dueDate,
      priority: withId.priority,
      ownerId: withId.ownerId,
      isCompleted: withId.isCompleted,
    );
    final updated = [...current, newTask];
    await _saveAll(updated);
    return updated;
  }

  Future<List<Task>> updateTask(List<Task> current, Task task) async {
    final updated = current.map((t) => t.id == task.id ? task : t).toList();
    await _saveAll(updated);
    return updated;
  }

  Future<List<Task>> deleteTask(List<Task> current, String taskId) async {
    final updated = current.where((t) => t.id != taskId).toList();
    await _saveAll(updated);
    return updated;
  }

  Future<List<Task>> toggleComplete(List<Task> current, Task task) async {
    final updated = current
        .map((t) => t.id == task.id ? t.copyWith(isCompleted: !t.isCompleted) : t)
        .toList();
    await _saveAll(updated);
    return updated;
  }
}

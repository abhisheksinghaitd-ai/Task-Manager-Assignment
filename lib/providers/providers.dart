import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final taskServiceProvider = Provider<TaskService>((ref) => TaskService());
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
class TaskListNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final TaskService _service;
  final String _ownerId;

  TaskListNotifier(this._service, this._ownerId) : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await _service.loadTasks();
      state = AsyncValue.data(all.where((t) => t.ownerId == _ownerId).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(Task task) async {
    final current = state.valueOrNull ?? [];
    final all = await _service.addTask(current, task);
    state = AsyncValue.data(all.where((t) => t.ownerId == _ownerId).toList());
  }

  Future<void> update(Task task) async {
    final current = state.valueOrNull ?? [];
    final all = await _service.updateTask(current, task);
    state = AsyncValue.data(all.where((t) => t.ownerId == _ownerId).toList());
  }

  Future<void> delete(String taskId) async {
    final current = state.valueOrNull ?? [];
    final all = await _service.deleteTask(current, taskId);
    state = AsyncValue.data(all.where((t) => t.ownerId == _ownerId).toList());
  }

  Future<void> toggleComplete(Task task) async {
    final current = state.valueOrNull ?? [];
    final all = await _service.toggleComplete(current, task);
    state = AsyncValue.data(all.where((t) => t.ownerId == _ownerId).toList());
  }
}

final taskListProvider =
    StateNotifierProvider<TaskListNotifier, AsyncValue<List<Task>>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  return TaskListNotifier(ref.watch(taskServiceProvider), user?.uid ?? '');
});

enum StatusFilter { all, completed, incomplete }

class TaskFilter {
  final Priority? priority;
  final StatusFilter status;

  const TaskFilter({this.priority, this.status = StatusFilter.all});

  TaskFilter copyWith({Priority? priority, StatusFilter? status, bool clearPriority = false}) {
    return TaskFilter(
      priority: clearPriority ? null : (priority ?? this.priority),
      status: status ?? this.status,
    );
  }
}

class TaskFilterNotifier extends StateNotifier<TaskFilter> {
  TaskFilterNotifier() : super(const TaskFilter());

  void setPriority(Priority? p) => state = state.copyWith(priority: p, clearPriority: p == null);
  void setStatus(StatusFilter s) => state = state.copyWith(status: s);
}

final taskFilterProvider =
    StateNotifierProvider<TaskFilterNotifier, TaskFilter>((ref) => TaskFilterNotifier());
final filteredTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(taskListProvider).valueOrNull ?? [];
  final filter = ref.watch(taskFilterProvider);

  final filtered = tasks.where((t) {
    final matchesPriority = filter.priority == null || t.priority == filter.priority;
    final matchesStatus = switch (filter.status) {
      StatusFilter.all => true,
      StatusFilter.completed => t.isCompleted,
      StatusFilter.incomplete => !t.isCompleted,
    };
    return matchesPriority && matchesStatus;
  }).toList();

  filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return filtered;
});

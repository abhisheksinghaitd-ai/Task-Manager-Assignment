import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../main.dart';
import '../models/task.dart';
import '../providers/providers.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});


  Map<String, List<Task>> _groupByDate(List<Task> tasks) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final endOfWeek = today.add(Duration(days: 7 - today.weekday));

    final groups = <String, List<Task>>{
      'Overdue': [],
      'Today': [],
      'Tomorrow': [],
      'This Week': [],
      'Later': [],
    };

    for (final t in tasks) {
      final due = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
      if (due.isBefore(today) && !t.isCompleted) {
        groups['Overdue']!.add(t);
      } else if (due == today) {
        groups['Today']!.add(t);
      } else if (due == tomorrow) {
        groups['Tomorrow']!.add(t);
      } else if (due.isAfter(tomorrow) && !due.isAfter(endOfWeek)) {
        groups['This Week']!.add(t);
      } else {
        groups['Later']!.add(t);
      }
    }

    groups.removeWhere((_, list) => list.isEmpty);
    return groups;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListProvider);
    final filteredTasks = ref.watch(filteredTasksProvider);
    final filter = ref.watch(taskFilterProvider);
    final filterNotifier = ref.read(taskFilterProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Purple header block, echoing the reference's "My tasks" banner.
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.grid_view_rounded, color: Colors.white70, size: 20),
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white70, size: 20),
                        onPressed: () => ref.read(authServiceProvider).signOut(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'My Tasks',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Filter chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip('All', filter.status == StatusFilter.all,
                        () => filterNotifier.setStatus(StatusFilter.all)),
                    _chip('Incomplete', filter.status == StatusFilter.incomplete,
                        () => filterNotifier.setStatus(StatusFilter.incomplete)),
                    _chip('Completed', filter.status == StatusFilter.completed,
                        () => filterNotifier.setStatus(StatusFilter.completed)),
                    Container(
                      height: 20,
                      width: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: Colors.grey.shade300,
                    ),
                    _chip('Any', filter.priority == null, () => filterNotifier.setPriority(null)),
                    for (final p in Priority.values)
                      _chip(
                        p.name[0].toUpperCase() + p.name.substring(1),
                        filter.priority == p,
                        () => filterNotifier.setPriority(p),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: tasksAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Something went wrong: $err')),
                data: (_) {
                  if (filteredTasks.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.checklist_rtl, size: 56, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text('No tasks here yet',
                              style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      ),
                    );
                  }

                  final grouped = _groupByDate(filteredTasks);

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                    children: [
                      for (final entry in grouped.entries) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10, top: 12),
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        for (final task in entry.value)
                          TaskCard(
                            task: task,
                            onToggle: () =>
                                ref.read(taskListProvider.notifier).toggleComplete(task),
                            onDelete: () => ref.read(taskListProvider.notifier).delete(task.id),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => TaskFormScreen(existingTask: task)),
                            ),
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TaskFormScreen()),
        ),
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.textDark,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? AppColors.primary : Colors.grey.shade300),
        ),
        showCheckmark: false,
      ),
    );
  }
}

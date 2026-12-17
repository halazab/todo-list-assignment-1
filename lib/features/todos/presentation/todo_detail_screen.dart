import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import 'todos_providers.dart';
import 'widgets/todo_form_sheet.dart';

class TodoDetailScreen extends ConsumerWidget {
  const TodoDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todo = ref.watch(todoProvider(id));
    final theme = Theme.of(context);

    if (todo == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Task not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit task',
            onPressed: () => showTodoFormSheet(context, todo: todo),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  todo.done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: todo.done
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    todo.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      decoration: todo.done ? TextDecoration.lineThrough : null,
                      color: todo.done ? theme.colorScheme.outline : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.l),
            Text(
              'Description',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              todo.description.isEmpty ? 'No description' : todo.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: todo.description.isEmpty
                    ? theme.colorScheme.outline
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            FilledButton.tonalIcon(
              icon: Icon(todo.done ? Icons.undo : Icons.check),
              label: Text(todo.done ? 'Mark as not done' : 'Mark as done'),
              onPressed: () =>
                  ref.read(todosProvider.notifier).toggleDone(todo.id),
            ),
          ],
        ),
      ),
    );
  }
}

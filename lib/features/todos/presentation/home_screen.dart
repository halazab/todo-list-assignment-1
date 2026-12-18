import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'todos_providers.dart';
import 'widgets/todo_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My To-Dos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/todo/new'),
        tooltip: 'Add todo',
        child: const Icon(Icons.add),
      ),
      body: todos.isEmpty
          ? const _EmptyState()
          : ListView.separated(
              // bottom padding so the FAB doesn't cover the last todo
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s,
                AppSpacing.s,
                AppSpacing.s,
                88,
              ),
              itemCount: todos.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.s),
              itemBuilder: (context, index) => TodoTile(todo: todos[index]),
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: AppSpacing.m),
          Text('Nothing here yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.l),
          FilledButton.icon(
            onPressed: () => context.push('/todo/new'),
            icon: const Icon(Icons.add),
            label: const Text('Add your first todo'),
          ),
        ],
      ),
    );
  }
}

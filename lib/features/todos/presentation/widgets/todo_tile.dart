import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models.dart';
import '../todos_providers.dart';

class TodoTile extends ConsumerWidget {
  const TodoTile({super.key, required this.todo});

  final Todo todo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.bodyLarge;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: Checkbox(
          value: todo.done,
          onChanged: (_) =>
              ref.read(todosProvider.notifier).toggleDone(todo.id),
        ),
        title: Text(
          todo.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: todo.done
              ? titleStyle?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.outline,
                )
              : titleStyle,
        ),
        subtitle: todo.dueDate == null ? null : Text(todo.dueDate!.shortDate),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete',
          onPressed: () => ref.read(todosProvider.notifier).delete(todo.id),
        ),
        onTap: () => context.push('/todo/${todo.id}'),
      ),
    );
  }
}

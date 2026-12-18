import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'todos_providers.dart';

/// The one screen for both creating and editing:
/// /todo/new starts blank, /todo/:id fills in the existing todo.
class TodoDetailScreen extends ConsumerStatefulWidget {
  const TodoDetailScreen({super.key, this.id});

  final String? id; // null => creating a new todo

  @override
  ConsumerState<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends ConsumerState<TodoDetailScreen> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  DateTime? _dueDate;
  bool _notFound = false;

  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController();
    _note = TextEditingController();

    if (widget.id != null) {
      final existing = ref.read(todoProvider(widget.id!));
      if (existing == null) {
        _notFound = true;
      } else {
        _title.text = existing.title;
        _note.text = existing.note;
        _dueDate = existing.dueDate;
      }
    }

    // the Save button stays disabled while the title is empty
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _canSave => _title.text.trim().isNotEmpty;

  void _save() {
    if (!_canSave) return;

    final notifier = ref.read(todosProvider.notifier);
    if (_isNew) {
      notifier.create(title: _title.text, note: _note.text, dueDate: _dueDate);
    } else {
      notifier.update(
        widget.id!,
        title: _title.text,
        note: _note.text,
        dueDate: _dueDate,
      );
    }
    _close();
  }

  void _delete() {
    ref.read(todosProvider.notifier).delete(widget.id!);
    _close();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/'); // opened directly, nowhere to pop back to
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_notFound) {
      return Scaffold(
        appBar: AppBar(title: const Text('Todo')),
        body: const Center(child: Text('Todo not found')),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'New todo' : 'Edit todo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              autofocus: _isNew,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Note',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            Text(
              'Due date',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    _dueDate?.shortDate ?? 'No due date',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          _dueDate == null ? theme.colorScheme.outline : null,
                    ),
                  ),
                ),
                if (_dueDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    tooltip: 'Clear due date',
                    onPressed: () => setState(() => _dueDate = null),
                  ),
                TextButton(
                  onPressed: _pickDate,
                  child: Text(_dueDate == null ? 'Pick a date' : 'Change'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.l),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                child: const Text('Save'),
              ),
            ),
            if (!_isNew) ...[
              const SizedBox(height: AppSpacing.s),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

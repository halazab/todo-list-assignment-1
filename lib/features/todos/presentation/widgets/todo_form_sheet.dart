import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../domain/models.dart';
import '../todos_providers.dart';

/// Bottom sheet used for both adding a task and editing one.
/// Pass [todo] when editing.
Future<void> showTodoFormSheet(BuildContext context, {Todo? todo}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => TodoFormSheet(todo: todo),
  );
}

class TodoFormSheet extends ConsumerStatefulWidget {
  const TodoFormSheet({super.key, this.todo});

  final Todo? todo;

  @override
  ConsumerState<TodoFormSheet> createState() => _TodoFormSheetState();
}

class _TodoFormSheetState extends ConsumerState<TodoFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;

  bool get _editing => widget.todo != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.todo?.title);
    _description = TextEditingController(text: widget.todo?.description);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(todosProvider.notifier);
    if (_editing) {
      notifier.update(
        widget.todo!.id,
        title: _title.text,
        description: _description.text,
      );
    } else {
      notifier.add(title: _title.text, description: _description.text);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // keep the form above the keyboard
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.l,
        AppSpacing.l + keyboard,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _editing ? 'Edit task' : 'New task',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.m),
              TextFormField(
                controller: _title,
                autofocus: !_editing,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.m),
              TextFormField(
                controller: _description,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_editing ? 'Save changes' : 'Add task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

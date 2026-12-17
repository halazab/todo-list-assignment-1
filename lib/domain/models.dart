class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.done = false,
  });

  final String id;
  final String title;
  final String description;
  final bool done;

  Todo copyWith({String? title, String? description, bool? done}) => Todo(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        done: done ?? this.done,
      );
}

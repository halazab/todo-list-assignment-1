class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.done = false,
    this.dueDate,
  });

  final String id;
  final String title;
  final String note;
  final bool done;
  final DateTime? dueDate;
}

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

extension DueDateFormat on DateTime {
  /// e.g. Dec 18, 2026
  String get shortDate => '${_monthNames[month - 1]} $day, $year';
}

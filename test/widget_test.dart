import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo_app/main.dart';

void main() {
  testWidgets('shows the tasks from the list', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    expect(find.text('Finish assignment 1'), findsOneWidget);
    expect(find.text('Charge laptop'), findsOneWidget);
    expect(find.text('Reply to Selam'), findsOneWidget);
  });

  testWidgets('a new task ends up on top of the list', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Buy milk');
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsOneWidget);

    final newTask = tester.getTopLeft(find.text('Buy milk')).dy;
    final firstSeeded = tester.getTopLeft(find.text('Finish assignment 1')).dy;
    expect(newTask, lessThan(firstSeeded));
  });

  testWidgets('tapping a task opens the details screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    await tester.tap(find.text('Finish assignment 1'));
    await tester.pumpAndSettle();

    expect(find.text('Task'), findsOneWidget);
    expect(
      find.text('To-do app with GoRouter and Riverpod, due Friday'),
      findsOneWidget,
    );
  });
}

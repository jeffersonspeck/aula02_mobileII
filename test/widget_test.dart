import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:todo_refatoracao_baguncado/app_root.dart';
import 'package:todo_refatoracao_baguncado/features/todos/domain/entities/todo.dart';
import 'package:todo_refatoracao_baguncado/features/todos/domain/repositories/todo_repository.dart';
import 'package:todo_refatoracao_baguncado/features/todos/presentation/manager/todo_viewmodel.dart';

// Mock Repository
class MockTodoRepository implements TodoRepository {
  @override
  Future<TodoFetchResult> fetchTodos({bool forceRefresh = false}) async {
    return const TodoFetchResult(todos: [], lastSyncLabel: 'Hoje');
  }

  @override
  Future<Todo> addTodo(String title) async {
    return Todo(id: 1, title: title, completed: false);
  }

  @override
  Future<void> updateCompleted({required int id, required bool completed}) async {}
}

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => TodoViewModel(MockTodoRepository()),
          ),
        ],
        child: const AppRoot(),
      ),
    );

    // Verify that the title is present
    expect(find.text('Todos'), findsOneWidget);
    
    // Verify that the floating action button is present
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}

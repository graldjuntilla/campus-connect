import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/app/app.dart';
import 'package:campus_connect/app/router.dart';
import 'package:campus_connect/core/auth/auth_provider.dart';
import 'package:campus_connect/features/students/domain/entities/student.dart';
import 'package:campus_connect/features/students/domain/repositories/student_repository.dart';
import 'package:campus_connect/features/students/presentation/providers/student_provider.dart';

class _FakeStudentRepository implements StudentRepository {
  @override
  Future<({List<Student> students, int total, int lastPage})> getStudents({
    int page = 1,
    String? search,
  }) async => (students: <Student>[], total: 0, lastPage: 1);

  @override
  Future<Student> getStudent(int id) async => Student(
        id: id,
        name: 'Deep Linked Student',
        email: 'deep@nemsu.edu.ph',
        course: 'BSCS',
        yearLevel: 3,
        createdAt: DateTime(2025, 1, 1),
      );

  @override
  Future<Student> createStudent(Map<String, dynamic> data) async =>
      throw UnimplementedError();

  @override
  Future<Student> updateStudent(int id, Map<String, dynamic> data) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteStudent(int id) async {}
}

void main() {
  testWidgets('Unauthenticated user is routed to LoginScreen and can open RegisterScreen',
      (tester) async {
    final auth = AuthController(
      initialInitialized: true,
      initialAuthenticated: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((_) => auth),
          studentRepositoryProvider.overrideWithValue(_FakeStudentRepository()),
        ],
        child: const CampusConnectApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in to your account'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsWidgets);
  });

  testWidgets('Student role cannot access /students and stays on /home',
      (tester) async {
    final auth = AuthController(
      initialInitialized: true,
      initialAuthenticated: true,
      initialUser: {'id': 1, 'name': 'Juan', 'role': 'student'},
    );

    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith((_) => auth),
        studentRepositoryProvider.overrideWithValue(_FakeStudentRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CampusConnectApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(NavigationBar), findsOneWidget);

    container.read(routerProvider).go('/students');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      container.read(routerProvider).routeInformationProvider.value.uri.path,
      '/home',
    );
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}



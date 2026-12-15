import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/features/students/domain/entities/student.dart';
import 'package:campus_connect/features/students/domain/repositories/student_repository.dart';
import 'package:campus_connect/features/students/presentation/providers/student_provider.dart';
import 'package:campus_connect/features/students/presentation/screens/student_detail_screen.dart';
import 'package:campus_connect/features/students/presentation/screens/student_form_screen.dart';
import 'package:campus_connect/models/chatbot_message.dart';
import 'package:campus_connect/models/grade.dart';
import 'package:campus_connect/screens/chatbot_screen.dart';
import 'package:campus_connect/screens/grades_screen.dart';

class _DeepLinkStudentRepo implements StudentRepository {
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
        studentNumber: '2023-00777',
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
  testWidgets('GradesScreen renders summary and grade items', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GradesScreen(
          loadGrades: () async => const GradeBookData(
            grades: [
              GradeItem(
                id: 1,
                subjectCode: 'CS 411',
                subjectName: 'Mobile Computing',
                midtermGrade: 91.0,
                finalGrade: 93.5,
                remarks: 'passed',
                semester: '1st',
                schoolYear: '2025-2026',
              ),
            ],
            totalSubjects: 1,
            passedCount: 1,
            averageFinalGrade: 93.5,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GradeBook'), findsOneWidget);
    expect(find.text('CS 411 · Mobile Computing'), findsOneWidget);
    expect(find.text('PASSED'), findsOneWidget);
  });

  testWidgets('ChatbotScreen loads history and sends message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChatbotScreen(
          loadHistory: () async => const [],
          sendMessage: (msg, {conversationId}) async => ChatbotReply(
            id: 1,
            conversationId: 'conv_1',
            userMessage: msg,
            botResponse: 'Enrollment is open until August 30.',
            botName: 'Campus',
            responseAt: '2026-01-01 08:00:00',
            suggestions: const ['Where is the Registrars Office?'],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('When is enrollment?'));
    await tester.pumpAndSettle();

    expect(find.text('Enrollment is open until August 30.'), findsOneWidget);
  });

  testWidgets('StudentDetailScreen and StudentFormScreen load student by ID on deep link',
      (tester) async {
    final repo = _DeepLinkStudentRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [studentRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: StudentDetailScreen(studentId: 42)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Deep Linked Student'), findsWidgets);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [studentRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: StudentFormScreen(studentId: 42)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Edit Student'), findsOneWidget);
    expect(find.text('Deep Linked Student'), findsOneWidget);
  });
}

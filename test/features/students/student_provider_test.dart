import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/features/students/domain/entities/student.dart';
import 'package:campus_connect/features/students/domain/repositories/student_repository.dart';
import 'package:campus_connect/features/students/presentation/providers/student_provider.dart';

class FakeStudentRepository implements StudentRepository {
  List<Student> studentsList = [];
  bool shouldThrow = false;

  @override
  Future<({List<Student> students, int total, int lastPage})> getStudents({
    int page = 1,
    String? search,
  }) async {
    if (shouldThrow) throw Exception('API Error');
    final filtered = search != null && search.isNotEmpty
        ? studentsList.where((s) => s.name.contains(search)).toList()
        : studentsList;
    return (students: List<Student>.from(filtered), total: filtered.length, lastPage: 1);
  }

  @override
  Future<Student> getStudent(int id) async =>
      studentsList.firstWhere((s) => s.id == id);

  @override
  Future<Student> createStudent(Map<String, dynamic> data) async {
    final newStudent = Student(
      id: studentsList.length + 1,
      name: data['name'] as String,
      email: data['email'] as String,
      course: data['course'] as String,
      yearLevel: data['year_level'] as int,
      studentNumber: data['student_number'] as String?,
      createdAt: DateTime.now(),
    );
    studentsList.add(newStudent);
    return newStudent;
  }

  @override
  Future<Student> updateStudent(int id, Map<String, dynamic> data) async {
    final idx = studentsList.indexWhere((s) => s.id == id);
    final updated = studentsList[idx].copyWith(
      name: data['name'] as String?,
      email: data['email'] as String?,
      course: data['course'] as String?,
      yearLevel: data['year_level'] as int?,
      studentNumber: data['student_number'] as String?,
    );
    studentsList[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteStudent(int id) async {
    if (shouldThrow) throw Exception('Delete Error');
    studentsList.removeWhere((s) => s.id == id);
  }
}

void main() {
  late FakeStudentRepository fakeRepo;
  late ProviderContainer container;

  setUp(() {
    fakeRepo = FakeStudentRepository();
    fakeRepo.studentsList = [
      Student(
        id: 1,
        name: 'Maria Clara',
        email: 'maria@nemsu.edu.ph',
        course: 'BSIT',
        yearLevel: 3,
        createdAt: DateTime(2025, 1, 1),
      ),
    ];
    container = ProviderContainer(
      overrides: [
        studentRepositoryProvider.overrideWithValue(fakeRepo),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('initial state and fetchStudents loads students', () async {
    final notifier = container.read(studentListProvider.notifier);
    await notifier.fetchStudents();
    final state = container.read(studentListProvider);

    expect(state.isLoading, false);
    expect(state.students.length, 1);
    expect(state.students.first.name, 'Maria Clara');
  });

  test('createStudent prepends student', () async {
    final notifier = container.read(studentListProvider.notifier);
    await notifier.fetchStudents();
    await notifier.createStudent({
      'name': 'Crisostomo Ibarra',
      'email': 'ibarra@nemsu.edu.ph',
      'course': 'BSCS',
      'year_level': 4,
    });
    final state = container.read(studentListProvider);

    expect(state.students.length, 2);
    expect(state.students.first.name, 'Crisostomo Ibarra');
    expect(state.total, 2);
  });

  test('optimistic delete removes immediately and restores on error', () async {
    final notifier = container.read(studentListProvider.notifier);
    await notifier.fetchStudents();

    fakeRepo.shouldThrow = true;
    await expectLater(
      notifier.deleteStudent(1),
      throwsA(isA<Exception>()),
    );

    final state = container.read(studentListProvider);
    expect(state.students.length, 1);
  });
}

class GradeItem {
  final int id;
  final String subjectCode;
  final String subjectName;
  final double? midtermGrade;
  final double? finalGrade;
  final String? remarks;
  final String semester;
  final String schoolYear;

  const GradeItem({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    this.midtermGrade,
    this.finalGrade,
    this.remarks,
    required this.semester,
    required this.schoolYear,
  });

  factory GradeItem.fromJson(Map<String, dynamic> json) => GradeItem(
        id: json['id'] as int,
        subjectCode: json['subject_code'] as String,
        subjectName: json['subject_name'] as String,
        midtermGrade: (json['midterm_grade'] as num?)?.toDouble(),
        finalGrade: (json['final_grade'] as num?)?.toDouble(),
        remarks: json['remarks'] as String?,
        semester: json['semester'] as String,
        schoolYear: json['school_year'] as String,
      );
}

class GradeBookData {
  final List<GradeItem> grades;
  final int totalSubjects;
  final int passedCount;
  final double? averageFinalGrade;

  const GradeBookData({
    required this.grades,
    required this.totalSubjects,
    required this.passedCount,
    this.averageFinalGrade,
  });

  factory GradeBookData.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map<String, dynamic>? ?? {};
    final list = (json['grades'] as List? ?? [])
        .map((e) => GradeItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return GradeBookData(
      grades: list,
      totalSubjects: summary['total_subjects'] as int? ?? list.length,
      passedCount: summary['passed_count'] as int? ?? 0,
      averageFinalGrade: (summary['average_final_grade'] as num?)?.toDouble(),
    );
  }
}

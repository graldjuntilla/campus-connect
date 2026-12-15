import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/student_model.dart';

class StudentRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<Map<String, dynamic>> getStudents({int page = 1, String? search}) async {
    try {
      final response = await _dio.get(
        ApiConstants.students,
        queryParameters: {
          'page': page,
          'per_page': ApiConstants.defaultPerPage,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      final data = response.data as Map<String, dynamic>;
      final items = (data['data'] as List)
          .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return {
        'students': items,
        'total': data['total'] as int,
        'last_page': data['last_page'] as int,
      };
    } on DioException catch (e) {
      throw DioClient.unwrapError(e);
    }
  }

  Future<StudentModel> getStudent(int id) async {
    try {
      final response = await _dio.get(ApiConstants.student(id));
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data') && data['data'] is Map) {
        return StudentModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return StudentModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.unwrapError(e);
    }
  }

  Future<StudentModel> createStudent(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.students, data: data);
      return StudentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.unwrapError(e);
    }
  }

  Future<StudentModel> updateStudent(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(ApiConstants.student(id), data: data);
      return StudentModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.unwrapError(e);
    }
  }

  Future<void> deleteStudent(int id) async {
    try {
      await _dio.delete(ApiConstants.student(id));
    } on DioException catch (e) {
      throw DioClient.unwrapError(e);
    }
  }
}



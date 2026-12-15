import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_connect/core/errors/app_exception.dart';
import 'package:campus_connect/core/network/dio_client.dart';

void main() {
  group('DioClient error mapping and unwrapping', () {
    test('unwrapError extracts wrapped NetworkException from DioException', () {
      final req = RequestOptions(path: '/students');
      final dioErr = DioException(
        requestOptions: req,
        type: DioExceptionType.connectionError,
        error: const NetworkException('No internet connection or server unreachable.'),
      );

      final unwrapped = DioClient.unwrapError(dioErr);
      expect(unwrapped, isA<NetworkException>());
      expect(unwrapped.message, contains('No internet'));
    });

    test('mapError maps 422 validation response to ClientException with errors', () {
      final req = RequestOptions(path: '/students');
      final res = Response(
        requestOptions: req,
        statusCode: 422,
        data: {
          'message': 'Validation failed.',
          'errors': {
            'email': ['This email is already registered.'],
          },
        },
      );
      final dioErr = DioException.badResponse(
        statusCode: 422,
        requestOptions: req,
        response: res,
      );

      final mapped = DioClient.mapError(dioErr);
      expect(mapped, isA<ClientException>());
      final client = mapped as ClientException;
      expect(client.statusCode, 422);
      expect(client.errors?['email'], ['This email is already registered.']);
    });
  });
}

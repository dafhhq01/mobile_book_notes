import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/response_entity.dart';
import '../domain/auth_models.dart';

class AuthRepository {
  const AuthRepository(this._dio);

  final Dio _dio;

  Future<ResponseEntity<LoginResponse>> login(LoginRequest request) async {
    try {
      final response = await _dio.post<JsonMap>(
        '/auth/login',
        data: request.toJson(),
      );
      final raw = response.data;
      if (raw == null) {
        throw const ApiException(
          statusCode: 500,
          message: 'Respons server kosong.',
        );
      }

      final entity = ResponseEntity<LoginResponse>.fromJson(raw, (rawData) {
        if (rawData is! JsonMap) {
          throw const ApiException(
            statusCode: 500,
            message: 'Format data login tidak valid.',
          );
        }
        return LoginResponse.fromJson(rawData);
      });

      if (!entity.status || entity.data == null) {
        throw ApiException(
          statusCode: entity.code,
          message: entity.displayMessage,
        );
      }

      return entity;
    } on DioException catch (error) {
      throw toApiException(error);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);

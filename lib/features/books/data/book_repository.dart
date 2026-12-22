import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/response_entity.dart';
import '../domain/book_models.dart';

class BookRepository {
  const BookRepository(this._dio);

  final Dio _dio;

  Future<ResponseEntity<List<Book>>> getBooks({
    required int page,
    required int limit,
    String? simulateError,
  }) async {
    try {
      final response = await _dio.get<JsonMap>(
        '/books',
        queryParameters: {'page': page, 'limit': limit},
        options: simulateError != null
            ? Options(headers: {'x-simulate-error': simulateError})
            : null,
      );
      final raw = response.data;
      if (raw == null) {
        throw const ApiException(
          statusCode: 500,
          message: 'Respons server kosong.',
        );
      }

      final entity = ResponseEntity<List<Book>>.fromJson(raw, (rawData) {
        if (rawData is! List) {
          return const <Book>[];
        }
        return rawData.whereType<JsonMap>().map(Book.fromJson).toList();
      });

      if (!entity.status) {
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

  Future<ResponseEntity<Book>> getBookById(int id) async {
    try {
      final response = await _dio.get<JsonMap>('/books/$id');
      final raw = response.data;
      if (raw == null) {
        throw const ApiException(
          statusCode: 500,
          message: 'Respons server kosong.',
        );
      }

      final entity = ResponseEntity<Book>.fromJson(raw, _parseSingleBook);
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

  Future<ResponseEntity<Book>> createBook(CreateBookRequest payload) {
    return _postBook(payload.toJson());
  }

  Future<ResponseEntity<Book>> triggerInvalidCreateSimulation() {
    return _postBook({'title': '', 'author': '', 'year': 'bukan-angka'});
  }

  Future<ResponseEntity<Book>> _postBook(JsonMap body) async {
    try {
      final response = await _dio.post<JsonMap>('/books', data: body);
      final raw = response.data;
      if (raw == null) {
        throw const ApiException(
          statusCode: 500,
          message: 'Respons server kosong.',
        );
      }

      final entity = ResponseEntity<Book>.fromJson(raw, _parseSingleBook);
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

  Book _parseSingleBook(Object? rawData) {
    if (rawData is! JsonMap) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format data buku tidak valid.',
      );
    }
    return Book.fromJson(rawData);
  }
}

final bookRepositoryProvider = Provider<BookRepository>(
  (ref) => BookRepository(ref.watch(dioProvider)),
);

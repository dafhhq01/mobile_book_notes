import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_models.freezed.dart';
part 'book_models.g.dart';

@freezed
abstract class Book with _$Book {
  const factory Book({
    required int id,
    required String title,
    required String author,
    required int year,
  }) = _Book;

  factory Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);
}

@freezed
abstract class CreateBookRequest with _$CreateBookRequest {
  const factory CreateBookRequest({
    required String title,
    required String author,
    required int year,
  }) = _CreateBookRequest;

  factory CreateBookRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateBookRequestFromJson(json);
}

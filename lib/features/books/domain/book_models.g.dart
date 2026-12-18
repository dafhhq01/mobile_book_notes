// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Book _$BookFromJson(Map<String, dynamic> json) => _Book(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  author: json['author'] as String,
  year: (json['year'] as num).toInt(),
);

Map<String, dynamic> _$BookToJson(_Book instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'author': instance.author,
  'year': instance.year,
};

_CreateBookRequest _$CreateBookRequestFromJson(Map<String, dynamic> json) =>
    _CreateBookRequest(
      title: json['title'] as String,
      author: json['author'] as String,
      year: (json['year'] as num).toInt(),
    );

Map<String, dynamic> _$CreateBookRequestToJson(_CreateBookRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'author': instance.author,
      'year': instance.year,
    };

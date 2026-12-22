typedef JsonMap = Map<String, dynamic>;

class MetaPagination {
  final int totalPages;
  final int totalData;
  final int totalDataPerPage;
  final int page;
  final int limit;

  const MetaPagination({
    required this.totalPages,
    required this.totalData,
    required this.totalDataPerPage,
    required this.page,
    required this.limit,
  });

  factory MetaPagination.fromJson(JsonMap json) {
    return MetaPagination(
      totalPages: json['totalPages'] as int? ?? 0,
      totalData: json['totalData'] as int? ?? 0,
      totalDataPerPage: json['totalDataPerPage'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 10,
    );
  }
}

class ResponseEntity<T> {
  final int code;
  final bool status;
  final dynamic message; // String | List<String>
  final T? data;
  final MetaPagination? meta;

  const ResponseEntity({
    required this.code,
    required this.status,
    required this.message,
    this.data,
    this.meta,
  });

  String get displayMessage {
    final rawMessage = message;
    if (rawMessage is List) {
      return rawMessage.join('\n');
    }
    return rawMessage?.toString() ?? 'Terjadi kesalahan pada server.';
  }

  factory ResponseEntity.fromJson(
    JsonMap json,
    T Function(Object? raw)? fromJsonT,
  ) {
    final rawData = json['data'];
    final rawMeta = json['meta'];

    return ResponseEntity<T>(
      code: json['code'] as int? ?? 500,
      status: json['status'] as bool? ?? false,
      message: json['message'] ?? 'Terjadi kesalahan pada server.',
      data: rawData != null && fromJsonT != null ? fromJsonT(rawData) : null,
      meta: rawMeta is JsonMap ? MetaPagination.fromJson(rawMeta) : null,
    );
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}

import 'package:dio/dio.dart';

import 'response_entity.dart';

class MockApiInterceptor extends Interceptor {
  static const String _dummyEmail = 'intern@lskk.co.id';
  static const String _dummyPassword = 'password123';
  static const String _tokenPrefix = 'mock-lskk-token-';

  final List<JsonMap> _books = <JsonMap>[
    {'id': 1, 'title': 'Bumi', 'author': 'Tere Liye', 'year': 2014},
    {
      'id': 2,
      'title': 'Negeri Para Bedebah',
      'author': 'Tere Liye',
      'year': 2012,
    },
    {'id': 3, 'title': 'Atomic Habits', 'author': 'James Clear', 'year': 2018},
    {
      'id': 4,
      'title': 'The Psychology of Money',
      'author': 'Morgan Housel',
      'year': 2020,
    },
    {'id': 5, 'title': 'Pulang', 'author': 'Tere Liye', 'year': 2015},
    {
      'id': 6,
      'title': 'Ayahku (Bukan) Pembohong',
      'author': 'Tere Liye',
      'year': 2011,
    },
    {
      'id': 7,
      'title': 'How to Win Friends and Influence People',
      'author': 'Dale Carnegie',
      'year': 1936,
    },
    {
      'id': 8,
      'title': 'The First 20 Hours',
      'author': 'Josh Kaufman',
      'year': 2013,
    },
    {
      'id': 9,
      'title': 'Negeri 5 Menara',
      'author': 'Ahmad Fuadi',
      'year': 2009,
    },
    {
      'id': 10,
      'title': 'Rich Dad Poor Dad',
      'author': 'Robert T. Kiyosaki',
      'year': 1997,
    },
    {
      'id': 11,
      'title': 'The Business School',
      'author': 'Robert T. Kiyosaki',
      'year': 2001,
    },
    {
      'id': 12,
      'title': 'Rumah untuk Alie',
      'author': 'Lenn Liu',
      'year': 2024,
    },
  ];

  int _nextId = 13;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final normalizedPath = _normalizePath(options.path);
    final method = options.method.toUpperCase();
    final simulateError = options.headers['x-simulate-error']?.toString();

    if (simulateError == '500') {
      return _reject(
        handler,
        options,
        500,
        'InternalDatabaseException: connection reset at /srv/api/books.ts:88',
      );
    }

    if (simulateError == '401') {
      return _reject(
        handler,
        options,
        401,
        'Sesi berakhir, silakan login kembali',
      );
    }

    if (method == 'POST' && normalizedPath == '/auth/login') {
      return _handleLogin(options, handler);
    }

    final authHeader = options.headers['Authorization']?.toString() ?? '';
    if (!authHeader.startsWith('Bearer $_tokenPrefix')) {
      return _reject(
        handler,
        options,
        401,
        'Sesi berakhir, silakan login kembali',
      );
    }

    if (method == 'GET' && normalizedPath == '/books') {
      return _handleGetBooks(options, handler);
    }

    if (method == 'POST' && normalizedPath == '/books') {
      return _handleCreateBook(options, handler);
    }

    final detailMatch = RegExp(r'^/books/(\d+)$').firstMatch(normalizedPath);
    if (method == 'GET' && detailMatch != null) {
      final id = int.parse(detailMatch.group(1)!);
      return _handleGetBookDetail(options, handler, id);
    }

    return _reject(handler, options, 404, 'Endpoint tidak ditemukan.');
  }

  void _handleLogin(RequestOptions options, RequestInterceptorHandler handler) {
    final body = _readBodyMap(options.data);
    final email = body['email']?.toString().trim() ?? '';
    final password = body['password']?.toString() ?? '';

    final validationErrors = <String>[];
    if (email.isEmpty || !email.contains('@')) {
      validationErrors.add('email harus berupa alamat email yang valid');
    }
    if (password.isEmpty) {
      validationErrors.add('password tidak boleh kosong');
    }

    if (validationErrors.isNotEmpty) {
      return _reject(handler, options, 400, validationErrors);
    }

    if (email != _dummyEmail || password != _dummyPassword) {
      return _reject(handler, options, 401, 'Email atau password salah.');
    }

    final token = '$_tokenPrefix${DateTime.now().millisecondsSinceEpoch}';
    return _resolve(handler, options, 200, {
      'code': 200,
      'status': true,
      'message': 'Login berhasil',
      'data': {'accessToken': token},
    });
  }

  void _handleGetBooks(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final rawPage =
        int.tryParse(options.queryParameters['page']?.toString() ?? '') ?? 1;
    final rawLimit =
        int.tryParse(options.queryParameters['limit']?.toString() ?? '') ?? 6;
    final limit = rawLimit < 1 ? 6 : rawLimit;

    final totalData = _books.length;
    final totalPages = totalData == 0 ? 1 : (totalData / limit).ceil();
    final page = rawPage.clamp(1, totalPages);
    final startIndex = (page - 1) * limit;
    final rawEndIndex = startIndex + limit;
    final endIndex = rawEndIndex > totalData ? totalData : rawEndIndex;

    final items = totalData == 0
        ? <JsonMap>[]
        : _books.sublist(startIndex, endIndex);

    return _resolve(handler, options, 200, {
      'code': 200,
      'status': true,
      'message': 'Berhasil',
      'data': items,
      'meta': {
        'totalPages': totalPages,
        'totalData': totalData,
        'totalDataPerPage': items.length,
        'page': page,
        'limit': limit,
      },
    });
  }

  void _handleGetBookDetail(
    RequestOptions options,
    RequestInterceptorHandler handler,
    int id,
  ) {
    JsonMap? found;
    for (final book in _books) {
      if (book['id'] == id) {
        found = book;
        break;
      }
    }

    if (found == null) {
      return _reject(handler, options, 404, 'Buku tidak ditemukan.');
    }

    return _resolve(handler, options, 200, {
      'code': 200,
      'status': true,
      'message': 'Berhasil',
      'data': found,
    });
  }

  void _handleCreateBook(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final body = _readBodyMap(options.data);
    final title = body['title']?.toString().trim() ?? '';
    final author = body['author']?.toString().trim() ?? '';
    final Object? rawYear = body['year'];
    final int? year = rawYear is int ? rawYear : null;

    final errors = <String>[];
    if (title.isEmpty) {
      errors.add('title tidak boleh kosong');
    }
    if (author.isEmpty) {
      errors.add('author tidak boleh kosong');
    }
    if (year == null) {
      errors.add('year harus berupa angka');
    } else if (year < 1000 || year > 2100) {
      errors.add('year harus berada di antara 1000 dan 2100');
    }

    if (errors.isNotEmpty) {
      return _reject(handler, options, 400, errors);
    }

    final JsonMap newBook = {
      'id': _nextId++,
      'title': title,
      'author': author,
      'year': year,
    };
    _books.insert(0, newBook);

    return _resolve(handler, options, 201, {
      'code': 201,
      'status': true,
      'message': 'Buku berhasil ditambahkan',
      'data': newBook,
    });
  }

  JsonMap _readBodyMap(Object? rawBody) {
    if (rawBody is JsonMap) {
      return rawBody;
    }
    if (rawBody is Map) {
      return JsonMap.from(rawBody);
    }
    return JsonMap();
  }

  String _normalizePath(String rawPath) {
    final withoutQuery = rawPath.split('?').first;
    final withLeadingSlash = withoutQuery.startsWith('/')
        ? withoutQuery
        : '/$withoutQuery';
    if (withLeadingSlash.length > 1 && withLeadingSlash.endsWith('/')) {
      return withLeadingSlash.substring(0, withLeadingSlash.length - 1);
    }
    return withLeadingSlash;
  }

  void _resolve(
    RequestInterceptorHandler handler,
    RequestOptions options,
    int statusCode,
    JsonMap data,
  ) {
    handler.resolve(
      Response<JsonMap>(
        requestOptions: options,
        statusCode: statusCode,
        data: data,
      ),
    );
  }

  void _reject(
    RequestInterceptorHandler handler,
    RequestOptions options,
    int statusCode,
    Object message,
  ) {
    final response = Response<JsonMap>(
      requestOptions: options,
      statusCode: statusCode,
      data: {'code': statusCode, 'status': false, 'message': message},
    );

    // callFollowingErrorInterceptor: true agar error diteruskan ke error interceptor (401/500).
    handler.reject(
      DioException(
        requestOptions: options,
        response: response,
        type: DioExceptionType.badResponse,
      ),
      true,
    );
  }
}

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

final api = ApiService(ApiConfig.baseUrl);

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiService {
  ApiService(this.baseUrl, {http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? _token;
  Map<String, dynamic>? _currentUser;

  Map<String, dynamic>? get currentUser =>
      _currentUser == null ? null : Map.unmodifiable(_currentUser!);
  bool get isAdmin => _currentUser?['role'] == 'admin';

  void logout() {
    _token = null;
    _currentUser = null;
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};

    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }

    if (authenticated) {
      if (_token == null) {
        throw ApiException('Silakan login terlebih dahulu.');
      }
      headers['Authorization'] = 'Bearer $_token';
    }

    final uri = Uri.parse('$baseUrl$path')
        .replace(queryParameters: queryParameters);
    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(const Duration(seconds: 15));
        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(const Duration(seconds: 15));
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
        default:
          throw ApiException('Metode request belum didukung.');
      }
    } on http.ClientException {
      throw ApiException(
        'Tidak bisa terhubung. Periksa Wi-Fi, alamat server, dan backend.',
      );
    } on FormatException {
      throw ApiException('Alamat server backend tidak valid.');
    } on TimeoutException {
      throw ApiException(
        'Backend tidak merespons. Pastikan server aktif dan alamat API benar.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw ApiException('Respons backend bukan JSON yang valid.');
    }

    final result = decoded is Map<String, dynamic> ? decoded : null;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(_readError(result));
    }

    if (result != null && result['success'] == false) {
      throw ApiException(_readError(result));
    }

    return result != null && result.containsKey('data')
        ? result['data']
        : decoded;
  }

  String _readError(Map<String, dynamic>? result) {
    final detail = result?['detail'];
    if (detail is List && detail.isNotEmpty && detail.first is Map) {
      final message = (detail.first as Map)['msg'];
      if (message != null) return message.toString();
    }
    return (result?['message'] ?? detail ?? 'Request gagal').toString();
  }

  List<Map<String, dynamic>> _asList(dynamic data) {
    if (data is! List) {
      throw ApiException('Format data dari backend tidak sesuai.');
    }
    return data.map((item) {
      if (item is! Map) {
        throw ApiException('Format item dari backend tidak sesuai.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is! Map) {
      throw ApiException('Format data dari backend tidak sesuai.');
    }
    return Map<String, dynamic>.from(data);
  }

  Future<void> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    await _request(
      'POST',
      '/auth/register',
      body: {'nama': nama, 'email': email, 'password': password},
    );
  }

  Future<void> login({required String email, required String password}) async {
    final data = _asMap(
      await _request(
        'POST',
        '/auth/login',
        body: {'email': email, 'password': password},
      ),
    );
    final token = data['access_token'];
    final user = data['user'];
    if (token is! String || token.isEmpty || user is! Map) {
      throw ApiException(
        'Respons login tidak berisi token atau data pengguna.',
      );
    }

    final account = Map<String, dynamic>.from(user);
    if (account['role'] != 'admin' && account['role'] != 'pengunjung') {
      throw ApiException('Role akun dari backend tidak dikenal.');
    }

    _token = token;
    _currentUser = account;
  }

  Future<List<Map<String, dynamic>>> getCategories() async =>
      _asList(await _request('GET', '/kategori'));

  Future<Map<String, dynamic>> createCategory(
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('POST', '/kategori', body: body, authenticated: true),
  );

  Future<Map<String, dynamic>> updateCategory(
    int id,
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('PUT', '/kategori/$id', body: body, authenticated: true),
  );

  Future<void> deleteCategory(int id) async {
    await _request('DELETE', '/kategori/$id', authenticated: true);
  }

  Future<List<Map<String, dynamic>>> getDestinations({int? categoryId}) async =>
      _asList(
        await _request(
          'GET',
          '/destinasi',
          queryParameters: categoryId == null
              ? null
              : {'kategori_id': categoryId.toString()},
        ),
      );

  Future<Map<String, dynamic>> createDestination(
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('POST', '/destinasi', body: body, authenticated: true),
  );

  Future<Map<String, dynamic>> updateDestination(
    int id,
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('PUT', '/destinasi/$id', body: body, authenticated: true),
  );

  Future<void> deleteDestination(int id) async {
    await _request('DELETE', '/destinasi/$id', authenticated: true);
  }

  Future<List<Map<String, dynamic>>> getSchedules({
    int? destinasiId,
    String? tanggal,
  }) async {
    final query = <String, String>{};
    if (destinasiId != null) query['destinasi_id'] = destinasiId.toString();
    if (tanggal != null) query['tanggal'] = tanggal;
    return _asList(
      await _request(
        'GET',
        '/jadwal',
        queryParameters: query.isEmpty ? null : query,
      ),
    );
  }

  Future<Map<String, dynamic>> createSchedule(
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('POST', '/jadwal', body: body, authenticated: true),
  );

  Future<Map<String, dynamic>> updateSchedule(
    int id,
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('PUT', '/jadwal/$id', body: body, authenticated: true),
  );

  Future<void> deleteSchedule(int id) async {
    await _request('DELETE', '/jadwal/$id', authenticated: true);
  }

  Future<List<Map<String, dynamic>>> getUsers() async =>
      _asList(await _request('GET', '/users', authenticated: true));

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> body) async =>
      _asMap(await _request('POST', '/users', body: body, authenticated: true));

  Future<Map<String, dynamic>> updateUser(
    int id,
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('PUT', '/users/$id', body: body, authenticated: true),
  );

  Future<void> deleteUser(int id) async {
    await _request('DELETE', '/users/$id', authenticated: true);
  }

  Future<List<Map<String, dynamic>>> getBookings() async =>
      _asList(await _request('GET', '/pemesanan', authenticated: true));

  Future<Map<String, dynamic>> getBooking(int id) async =>
      _asMap(await _request('GET', '/pemesanan/$id', authenticated: true));

  Future<Map<String, dynamic>> createBooking({
    required int jadwalId,
    required int jumlahTiket,
  }) async => _asMap(
    await _request(
      'POST',
      '/pemesanan',
      authenticated: true,
      body: {'jadwal_id': jadwalId, 'jumlah_tiket': jumlahTiket},
    ),
  );

  Future<Map<String, dynamic>> updateBooking(
    int id, {
    required int jadwalId,
    required int jumlahTiket,
    required String status,
  }) async => _asMap(
    await _request(
      'PUT',
      '/pemesanan/$id',
      authenticated: true,
      body: {
        'jadwal_id': jadwalId,
        'jumlah_tiket': jumlahTiket,
        'status': status,
      },
    ),
  );

  Future<void> deleteBooking(int id) async {
    await _request('DELETE', '/pemesanan/$id', authenticated: true);
  }

  Future<List<Map<String, dynamic>>> getTickets({int? bookingId}) async {
    return _asList(
      await _request(
        'GET',
        '/tiket',
        authenticated: true,
        queryParameters: bookingId == null
            ? null
            : {'pemesanan_id': bookingId.toString()},
      ),
    );
  }

  Future<List<Map<String, dynamic>>> getBookingTickets(int bookingId) async =>
      _asList(
        await _request(
          'GET',
          '/pemesanan/$bookingId/tiket',
          authenticated: true,
        ),
      );

  Future<List<Map<String, dynamic>>> addBookingTickets(
    int bookingId,
    int count,
  ) async => _asList(
    await _request(
      'POST',
      '/pemesanan/$bookingId/tiket',
      authenticated: true,
      body: {'jumlah_tiket': count},
    ),
  );

  Future<Map<String, dynamic>> updateTicket(
    int id, {
    required String status,
  }) async => _asMap(
    await _request(
      'PUT',
      '/tiket/$id',
      authenticated: true,
      body: {'status': status},
    ),
  );

  Future<void> deleteTicket(int id) async {
    await _request('DELETE', '/tiket/$id', authenticated: true);
  }

  Future<List<Map<String, dynamic>>> getTransactions({int? bookingId}) async =>
      _asList(
        await _request(
          'GET',
          '/transaksi',
          authenticated: true,
          queryParameters: bookingId == null
              ? null
              : {'pemesanan_id': bookingId.toString()},
        ),
      );

  Future<Map<String, dynamic>> createTransaction(
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('POST', '/transaksi', body: body, authenticated: true),
  );

  Future<Map<String, dynamic>> updateTransaction(
    int id,
    Map<String, dynamic> body,
  ) async => _asMap(
    await _request('PUT', '/transaksi/$id', body: body, authenticated: true),
  );

  Future<void> deleteTransaction(int id) async {
    await _request('DELETE', '/transaksi/$id', authenticated: true);
  }

  Future<Map<String, dynamic>> getProfile() async =>
      _asMap(await _request('GET', '/auth/me', authenticated: true));

  Future<Map<String, dynamic>> updateProfile({
    required String nama,
    required String email,
  }) async {
    final profile = _asMap(
      await _request(
        'PUT',
        '/auth/me',
        authenticated: true,
        body: {'nama': nama, 'email': email},
      ),
    );
    _currentUser = profile;
    return profile;
  }

  Future<void> updatePassword({
    required String passwordLama,
    required String passwordBaru,
  }) async {
    await _request(
      'PUT',
      '/auth/password',
      authenticated: true,
      body: {'password_lama': passwordLama, 'password_baru': passwordBaru},
    );
  }
}

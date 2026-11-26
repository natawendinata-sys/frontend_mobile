import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend_mobile/services/api_service.dart';

void main() {
  test(
    'login retains backend role and uses the returned bearer token',
    () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/auth/login') {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Login berhasil',
              'data': {
                'access_token': 'test-token',
                'token_type': 'bearer',
                'user': {
                  'id': 12,
                  'nama': 'Admin',
                  'email': 'admin@example.test',
                  'role': 'admin',
                  'aktif': true,
                },
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Data akun berhasil diambil',
            'data': {'id': 12, 'role': 'admin'},
          }),
          200,
        );
      });
      final service = ApiService('http://localhost:8001', client: client);

      await service.login(email: 'admin@example.test', password: 'password');
      final profile = await service.getProfile();

      expect(service.isAdmin, isTrue);
      expect(service.currentUser?['role'], 'admin');
      expect(profile['id'], 12);
      expect(requests.last.headers['Authorization'], 'Bearer test-token');
      client.close();
    },
  );

  test('schedule filters and booking payload match backend contract', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path == '/auth/login') {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Login berhasil',
            'data': {
              'access_token': 'visitor-token',
              'user': {'id': 7, 'role': 'pengunjung'},
            },
          }),
          200,
        );
      }
      if (request.url.path == '/jadwal') {
        return http.Response(
          jsonEncode({'success': true, 'message': 'OK', 'data': []}),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Pemesanan berhasil dibuat',
          'data': {'id': 3, 'kode_pemesanan': 'RSV-TEST'},
        }),
        201,
      );
    });
    final service = ApiService('http://localhost:8001', client: client);

    await service.login(email: 'visitor@example.test', password: 'password');
    await service.getSchedules(destinasiId: 5, tanggal: '2026-11-18');
    await service.createBooking(jadwalId: 9, jumlahTiket: 2);

    expect(requests[1].url.queryParameters, {
      'destinasi_id': '5',
      'tanggal': '2026-11-18',
    });
    expect(jsonDecode(requests.last.body), {'jadwal_id': 9, 'jumlah_tiket': 2});
    expect(requests.last.headers['Authorization'], 'Bearer visitor-token');
    client.close();
  });

  test('transaction and ticket CRUD endpoints invoke expected methods', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path == '/auth/login') {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'access_token': 'admin-token',
              'user': {'id': 1, 'role': 'admin'},
            },
          }),
          200,
        );
      }
      if (request.url.path == '/transaksi' && request.method == 'POST') {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {'id': 99, 'kode_transaksi': 'TRX-99'},
          }),
          201,
        );
      }
      if (request.url.path == '/transaksi/99' && request.method == 'DELETE') {
        return http.Response(
          jsonEncode({'success': true, 'message': 'Deleted', 'data': {'id': 99}}),
          200,
        );
      }
      if (request.url.path == '/tiket/55' && request.method == 'DELETE') {
        return http.Response(
          jsonEncode({'success': true, 'message': 'Deleted', 'data': {'id': 55}}),
          200,
        );
      }
      return http.Response(jsonEncode({'success': true, 'data': []}), 200);
    });
    final authedService = ApiService('http://localhost:8001', client: client);
    await authedService.login(email: 'admin@gmail.com', password: 'password');

    await authedService.createTransaction({'pemesanan_id': 1, 'jumlah': 10000, 'status': 'lunas'});
    await authedService.deleteTransaction(99);
    await authedService.deleteTicket(55);

    expect(requests.any((r) => r.method == 'POST' && r.url.path == '/transaksi'), isTrue);
    expect(requests.any((r) => r.method == 'DELETE' && r.url.path == '/transaksi/99'), isTrue);
    expect(requests.any((r) => r.method == 'DELETE' && r.url.path == '/tiket/55'), isTrue);
    client.close();
  });
}

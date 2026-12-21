import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/book_review.dart';

/// Layanan REST API untuk mengirim dan membaca ulasan buku via JSONPlaceholder.
class ReviewApiService {
  ReviewApiService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /// Mengirim ulasan baru ke endpoint POST `https://jsonplaceholder.typicode.com/posts`.
  Future<BookReview> postReview(BookReview review) async {
    final uri = Uri.https('jsonplaceholder.typicode.com', '/posts');

    try {
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(review.toJson()),
          )
          .timeout(timeout);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Gagal mengirim ulasan (HTTP ${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons ulasan tidak valid.');
      }

      return BookReview.fromJson(decoded);
    } on TimeoutException {
      throw Exception(
        'Pengiriman ulasan melewati batas waktu (${timeout.inSeconds} detik).',
      );
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Ulasan disimpan sebagai draf.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server ulasan.');
    } on FormatException {
      throw Exception('Gagal memproses respons server ulasan.');
    }
  }

  /// Mengambil contoh daftar ulasan dari endpoint GET `https://jsonplaceholder.typicode.com/posts`.
  Future<List<BookReview>> fetchReviews({int limit = 5}) async {
    final uri = Uri.https(
      'jsonplaceholder.typicode.com',
      '/posts',
      {'_limit': '$limit'},
    );

    try {
      final response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode != 200) {
        throw Exception('Gagal memuat ulasan (HTTP ${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Format respons daftar ulasan tidak valid.');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(BookReview.fromJson)
          .toList();
    } on TimeoutException {
      throw Exception(
        'Permintaan ulasan melewati batas waktu (${timeout.inSeconds} detik).',
      );
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server ulasan.');
    } on FormatException {
      throw Exception('Gagal memproses data ulasan dari server.');
    }
  }
}

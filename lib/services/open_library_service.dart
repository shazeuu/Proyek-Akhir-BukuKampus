import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/book.dart';

/// Layanan REST API untuk mencari katalog buku melalui Open Library Search API.
class OpenLibraryService {
  OpenLibraryService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /// Mencari buku berdasarkan kata kunci [query] dari Open Library.
  Future<List<Book>> searchBooks(String query, {int limit = 15}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return const [];

    final uri = Uri.https(
      'openlibrary.org',
      '/search.json',
      {
        'q': cleanQuery,
        'limit': '$limit',
        'fields': 'key,title,author_name,first_publish_year,cover_i',
      },
    );

    try {
      final response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode != 200) {
        throw Exception('Gagal memuat katalog (HTTP ${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons tidak valid.');
      }

      final rawDocs = decoded['docs'];
      if (rawDocs is! List) return const [];

      return rawDocs
          .whereType<Map<String, dynamic>>()
          .map(Book.fromJson)
          .toList();
    } on TimeoutException {
      throw Exception(
        'Permintaan ke Open Library melewati batas waktu (${timeout.inSeconds} detik).',
      );
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server Open Library.');
    } on FormatException {
      throw Exception('Gagal memproses data dari Open Library.');
    }
  }
}

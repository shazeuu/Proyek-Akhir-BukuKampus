import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/open_library_service.dart';
import '../storage/local_database.dart';

/// Mengelola daftar katalog buku referensi, pencarian Open Library, dan cache SQLite.
class CatalogState extends ChangeNotifier {
  CatalogState({
    this._api,
    this._db,
  });

  final OpenLibraryService? _api;
  final LocalDatabase? _db;

  static const List<Book> _seedBooks = [
    Book(
      id: 'ol_flutter_apprentice',
      title: 'Flutter Apprentice',
      author: 'raywenderlich Team',
      publishYear: 2021,
    ),
    Book(
      id: 'ol_clean_code',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      publishYear: 2008,
    ),
    Book(
      id: 'ol_algoritma_struktur_data',
      title: 'Algoritma & Struktur Data',
      author: 'Rinaldi Munir',
      publishYear: 2022,
    ),
    Book(
      id: 'ol_sistem_basis_data',
      title: 'Pengantar Sistem Basis Data',
      author: 'Abdul Kadir',
      publishYear: 2020,
    ),
    Book(
      id: 'ol_rekayasa_perangkat_lunak',
      title: 'Rekayasa Perangkat Lunak',
      author: 'Roger S. Pressman',
      publishYear: 2019,
    ),
    Book(
      id: 'ol_jaringan_komputer',
      title: 'Jaringan Komputer',
      author: 'Andrew S. Tanenbaum',
      publishYear: 2021,
    ),
  ];

  String _query = '';
  List<Book> _books = List.of(_seedBooks);
  Future<List<Book>>? _searchFuture;
  bool _isFromCache = false;
  String? _cacheNotice;

  String get query => _query;
  List<Book> get books => List.unmodifiable(_books);
  Future<List<Book>>? get searchFuture => _searchFuture;
  bool get isFromCache => _isFromCache;
  String? get cacheNotice => _cacheNotice;

  /// Memuat hasil pencarian terakhir dari tabel SQLite `search_cache`.
  Future<void> loadCached() async {
    if (_db == null) return;
    final cached = await _db.getCachedBooks();
    if (cached.isNotEmpty) {
      _books = cached;
      _isFromCache = true;
      _cacheNotice = 'Menampilkan ${cached.length} buku terakhir dari cache lokal.';
      _searchFuture = null;
      notifyListeners();
    }
  }

  /// Mencari buku melalui API Open Library dengan fallback cache SQLite offline-first.
  Future<List<Book>> search(String keyword) {
    _query = keyword.trim();
    if (_query.isEmpty) {
      _books = List.of(_seedBooks);
      _isFromCache = false;
      _cacheNotice = null;
      _searchFuture = null;
      notifyListeners();
      return Future.value(books);
    }

    if (_api == null) {
      final lower = _query.toLowerCase();
      _books = _seedBooks
          .where(
            (b) =>
                b.title.toLowerCase().contains(lower) ||
                b.author.toLowerCase().contains(lower) ||
                (b.publishYear?.toString().contains(lower) ?? false),
          )
          .toList();
      _isFromCache = false;
      _cacheNotice = null;
      _searchFuture = null;
      notifyListeners();
      return Future.value(books);
    }

    final future = _fetchWithCache(_query);
    _searchFuture = future;
    future.ignore();
    notifyListeners();
    return future;
  }

  Future<List<Book>> _fetchWithCache(String cleanQuery) async {
    try {
      final results = await _api!.searchBooks(cleanQuery);
      if (results.isNotEmpty && _db != null) {
        await _db.replaceSearchCache(cleanQuery, results);
      }
      _books = results;
      _isFromCache = false;
      _cacheNotice = null;
      notifyListeners();
      return results;
    } catch (_) {
      if (_db != null) {
        var cached = await _db.getCachedBooks(query: cleanQuery);
        if (cached.isEmpty) {
          cached = await _db.getCachedBooks();
        }
        if (cached.isNotEmpty) {
          _books = cached;
          _isFromCache = true;
          _cacheNotice =
              'Koneksi gagal atau timeout. Menampilkan hasil dari cache lokal (offline).';
          notifyListeners();
          return cached;
        }
      }
      _isFromCache = false;
      _cacheNotice = null;
      notifyListeners();
      rethrow;
    }
  }

  void clearSearch() {
    _query = '';
    _books = List.of(_seedBooks);
    _isFromCache = false;
    _cacheNotice = null;
    _searchFuture = null;
    notifyListeners();
  }
}

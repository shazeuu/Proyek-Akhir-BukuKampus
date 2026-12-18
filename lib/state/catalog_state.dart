import 'package:flutter/foundation.dart';

import '../models/book.dart';

/// Mengelola daftar katalog buku referensi dan pencarian kata kunci lokal.
class CatalogState extends ChangeNotifier {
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

  String get query => _query;
  List<Book> get books => List.unmodifiable(_books);

  void search(String keyword) {
    _query = keyword.trim();
    if (_query.isEmpty) {
      _books = List.of(_seedBooks);
    } else {
      final lower = _query.toLowerCase();
      _books = _seedBooks
          .where(
            (b) =>
                b.title.toLowerCase().contains(lower) ||
                b.author.toLowerCase().contains(lower) ||
                (b.publishYear?.toString().contains(lower) ?? false),
          )
          .toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    if (_query.isEmpty && _books.length == _seedBooks.length) return;
    _query = '';
    _books = List.of(_seedBooks);
    notifyListeners();
  }
}

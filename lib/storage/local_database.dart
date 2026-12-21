import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../models/reading_item.dart';

/// Mengelola database lokal SQLite (3 tabel sesuai Tabel 3 Proposal)
/// dengan parameterized query untuk mendukung pola offline-first.
class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  static const String _dbName = 'bukukampus.db';
  static const int _dbVersion = 1;

  static const String tableSearchCache = 'search_cache';
  static const String tableReadingItems = 'reading_items';
  static const String tableReviewDrafts = 'review_drafts';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableSearchCache (
            id TEXT PRIMARY KEY,
            query TEXT NOT NULL,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            publish_year INTEGER,
            cover_url TEXT,
            cached_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableReadingItems (
            book_id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            publish_year INTEGER,
            cover_url TEXT,
            status TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableReviewDrafts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id TEXT NOT NULL,
            book_title TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // ==================== SEARCH CACHE (Tahap 2.4) ====================

  Future<void> replaceSearchCache(String query, List<Book> books) async {
    final db = await database;
    final cleanQuery = query.trim().toLowerCase();
    final now = DateTime.now();

    await db.transaction((txn) async {
      await txn.delete(
        tableSearchCache,
        where: 'query = ?',
        whereArgs: [cleanQuery],
      );
      for (final book in books) {
        await txn.insert(
          tableSearchCache,
          book.toMap(query: cleanQuery, cachedAt: now),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<Book>> getCachedBooks({String? query}) async {
    final db = await database;
    final cleanQuery = query?.trim().toLowerCase() ?? '';
    final rows = cleanQuery.isEmpty
        ? await db.query(tableSearchCache, orderBy: 'cached_at DESC')
        : await db.query(
            tableSearchCache,
            where: 'query = ?',
            whereArgs: [cleanQuery],
            orderBy: 'cached_at DESC',
          );
    return rows.map(Book.fromMap).toList();
  }

  // ==================== READING ITEMS (CRUD) ====================

  Future<List<ReadingItem>> getReadingItems() async {
    final db = await database;
    final rows = await db.query(
      tableReadingItems,
      orderBy: 'updated_at DESC',
    );
    return rows.map(ReadingItem.fromMap).toList();
  }

  Future<void> upsertReadingItem(ReadingItem item) async {
    final db = await database;
    await db.insert(
      tableReadingItems,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteReadingItem(String bookId) async {
    final db = await database;
    await db.delete(
      tableReadingItems,
      where: 'book_id = ?',
      whereArgs: [bookId],
    );
  }

  Future<void> clearReadingItems() async {
    final db = await database;
    await db.delete(tableReadingItems);
  }

  // ==================== REVIEW DRAFTS (Tahap 2.5) ====================

  Future<List<BookReview>> getReviews() async {
    final db = await database;
    final rows = await db.query(
      tableReviewDrafts,
      orderBy: 'created_at DESC',
    );
    return rows.map(BookReview.fromMap).toList();
  }

  Future<int> insertReview(BookReview review) async {
    final db = await database;
    return db.insert(tableReviewDrafts, review.toMap());
  }

  Future<List<BookReview>> getPendingReviews() async {
    final db = await database;
    final rows = await db.query(
      tableReviewDrafts,
      where: 'is_synced = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );
    return rows.map(BookReview.fromMap).toList();
  }

  Future<void> markReviewSynced(int id) async {
    final db = await database;
    await db.update(
      tableReviewDrafts,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateReview(int id, BookReview review) async {
    final db = await database;
    await db.update(
      tableReviewDrafts,
      review.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteReviewById(int id) async {
    final db = await database;
    await db.delete(
      tableReviewDrafts,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearReviews() async {
    final db = await database;
    await db.delete(tableReviewDrafts);
  }
}

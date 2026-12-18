import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../models/reading_item.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import 'review_page.dart';

/// Halaman detail buku yang menerima passing data berupa object model [Book].
class BookDetailPage extends StatefulWidget {
  const BookDetailPage({super.key, required this.book});

  final Book book;

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    final existing =
        context.read<ReadingListState>().findByBookId(widget.book.id);
    _selectedStatus = existing?.status ?? ReadingStatus.inginDibaca;
  }

  void _saveReadingStatus() {
    context.read<ReadingListState>().saveBook(widget.book, _selectedStatus);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Disimpan sebagai "${ReadingStatus.labelOf(_selectedStatus)}"',
        ),
      ),
    );
  }

  void _removeFromReadingList() {
    context.read<ReadingListState>().removeBook(widget.book.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Buku dihapus dari daftar bacaan')),
    );
  }

  void _openReviewPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewPage(initialBook: widget.book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final savedItem = context.select<ReadingListState, ReadingItem?>(
      (state) => state.findByBookId(widget.book.id),
    );
    final bookReviews = context.select<ReviewState, List<BookReview>>(
      (state) => state.reviewsForBook(widget.book.id),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Buku')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 112,
              height: 152,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 52,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.book.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.book.author}${widget.book.publishYear != null ? ' • ${widget.book.publishYear}' : ''}',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Status Daftar Bacaan',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ReadingStatus.all.map((status) {
                      return ChoiceChip(
                        label: Text(ReadingStatus.labelOf(status)),
                        selected: _selectedStatus == status,
                        onSelected: (_) {
                          setState(() {
                            _selectedStatus = status;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const Key('detail_save_status'),
                    onPressed: _saveReadingStatus,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: Text(
                      savedItem == null
                          ? 'Simpan ke Daftar Bacaan'
                          : 'Perbarui Status Bacaan',
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('detail_write_review'),
                    onPressed: _openReviewPage,
                    icon: const Icon(Icons.rate_review_outlined),
                    label: const Text('Tulis Ulasan Pribadi'),
                  ),
                  if (savedItem != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      key: const Key('detail_remove_book'),
                      onPressed: _removeFromReadingList,
                      icon: Icon(Icons.delete_outline, color: scheme.error),
                      label: Text(
                        'Hapus dari Daftar Bacaan',
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Catatan Ulasan Buku (${bookReviews.length})',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (bookReviews.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Belum ada ulasan pribadi untuk buku ini.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...bookReviews.map(
              (review) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(review.content),
                    subtitle: Text(
                      '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

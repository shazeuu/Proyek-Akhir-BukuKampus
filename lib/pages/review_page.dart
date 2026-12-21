import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../state/catalog_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';
import 'read_book_page.dart';

/// Tab 3 (atau dibuka dari Bacaanku): Halaman daftar ulasan buku tersimpan.
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, this.initialBook});

  final Book? initialBook;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final List<String> monthNames = const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  // Membuka halaman Baca Buku sambil menampilkan ulasan milik pengguna.
  void openBookDetail(BookReview review, List<Book> catalogBooks) {
    Book targetBook = Book(
      id: review.bookId,
      title: review.bookTitle,
      author: 'Penulis Referensi',
    );
    for (final book in catalogBooks) {
      if (book.id == review.bookId || book.title == review.bookTitle) {
        targetBook = book;
        break;
      }
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadBookPage(
          book: targetBook,
          showUserReviews: true,
        ),
      ),
    );
  }

  // Menampilkan dialog konfirmasi sebelum menghapus ulasan.
  void confirmDelete(ReviewState state, BookReview review) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Ulasan'),
        content: Text('Hapus ulasan untuk "${review.bookTitle}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              state.deleteReview(review.id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ulasan berhasil dihapus.')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // Memisahkan label bab (jika berformat [Bab ...]) dari isi ulasan.
  String extractChapterLabel(String content, int index) {
    if (content.startsWith('[') && content.contains(']')) {
      final endIndex = content.indexOf(']');
      if (endIndex > 1) {
        return content.substring(1, endIndex);
      }
    }
    final lower = content.toLowerCase();
    if (lower.startsWith('bab ')) {
      final parts = content.split(' ');
      if (parts.length >= 2) {
        return 'Bab ${parts[1]}';
      }
    }
    return index.isEven ? 'Catatan Pribadi' : 'Ringkasan';
  }

  String extractBodyText(String content) {
    if (content.startsWith('[') && content.contains(']')) {
      final endIndex = content.indexOf(']');
      if (endIndex > 1 && endIndex + 1 < content.length) {
        return content.substring(endIndex + 1).trim();
      }
    }
    return content;
  }

  String formatShortDate(DateTime date) {
    return '${date.day} ${monthNames[date.month - 1]}';
  }

  Color getBadgeBgColor(int index, bool isDark) {
    final slot = index % 3;
    if (slot == 0) {
      return isDark ? AppColors.darkLavenderBlush : AppColors.lavenderBlush;
    }
    if (slot == 1) {
      return isDark ? AppColors.darkPeachCoral : AppColors.peachCoral;
    }
    return isDark ? AppColors.darkSkyBlue : AppColors.skyBlue;
  }

  Color getBadgeTextColor(int index, bool isDark) {
    final slot = index % 3;
    if (slot == 0) {
      return isDark ? AppColors.darkOnLavenderBlush : AppColors.onLavenderBlush;
    }
    if (slot == 1) {
      return isDark ? AppColors.darkOnPeachCoral : AppColors.onPeachCoral;
    }
    return isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catalogBooks = context.watch<CatalogState>().books;
    final canPop = Navigator.canPop(context);

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkTabBackground : AppColors.tabBackground;
    final emptyCardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final errorColor = isDark ? AppColors.darkError : AppColors.error;
    final errorBgColor =
        isDark ? AppColors.darkErrorContainer : AppColors.errorContainer;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Consumer<ReviewState>(
          builder: (context, state, child) {
            final displayedReviews = widget.initialBook != null
                ? state.reviewsForBook(widget.initialBook!.id)
                : state.reviews;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Header Atas: Judul "Ulasan Buku" (dan tombol kembali jika di-push)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      if (canPop) ...[
                        IconButton(
                          tooltip: 'Kembali',
                          onPressed: () => Navigator.pop(context),
                          style: IconButton.styleFrom(
                            backgroundColor: buttonBgColor,
                            foregroundColor: textColor,
                            minimumSize: const Size(40, 40),
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          'Ulasan Buku',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Daftar Seluruh Kartu Ulasan Buku
                Expanded(
                  child: displayedReviews.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: [
                            Card(
                              color: emptyCardColor,
                              elevation: 0,
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(color: borderColor),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.rate_review_outlined,
                                      size: 40,
                                      color: secondaryTextColor,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      widget.initialBook != null
                                          ? 'Belum ada ulasan untuk buku ini.'
                                          : 'Belum ada ulasan tersimpan.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: secondaryTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: displayedReviews.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final review = displayedReviews[index];
                            final chapterLabel =
                                extractChapterLabel(review.content, index);
                            final bodyText = extractBodyText(review.content);
                            final badgeBg = getBadgeBgColor(index, isDark);
                            final badgeText = getBadgeTextColor(index, isDark);

                            return Card(
                              key: Key('review_card_${review.id}'),
                              color: cardColor,
                              elevation: 0,
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Baris atas: badge bab & tanggal
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: badgeBg,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                chapterLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: badgeText,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          formatShortDate(review.createdAt),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: secondaryTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),

                                    // Judul buku
                                    Text(
                                      review.bookTitle,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),

                                    // Isi ulasan
                                    Text(
                                      bodyText,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: textColor,
                                        height: 1.45,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Baris aksi: hapus ulasan & lihat detail buku
                                    Row(
                                      children: [
                                        IconButton(
                                          key: Key(
                                            'review_delete_${review.id}',
                                          ),
                                          tooltip: 'Hapus ulasan',
                                          onPressed: () =>
                                              confirmDelete(state, review),
                                          style: IconButton.styleFrom(
                                            backgroundColor: errorBgColor,
                                            foregroundColor: errorColor,
                                            minimumSize: const Size(34, 34),
                                            padding: EdgeInsets.zero,
                                          ),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 16,
                                          ),
                                        ),
                                        const Spacer(),
                                        TextButton(
                                          onPressed: () => openBookDetail(
                                            review,
                                            catalogBooks,
                                          ),
                                          style: TextButton.styleFrom(
                                            foregroundColor: primaryColor,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            minimumSize: const Size(0, 32),
                                            tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                          child: const Text(
                                            'Lihat detail buku →',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

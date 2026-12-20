import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../state/catalog_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';
import 'book_detail_page.dart';

/// Halaman daftar seluruh ulasan tersimpan.
class ReviewDetailPage extends StatefulWidget {
  const ReviewDetailPage({super.key});

  @override
  State<ReviewDetailPage> createState() => _ReviewDetailPageState();
}

class _ReviewDetailPageState extends State<ReviewDetailPage> {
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

  // Membuka halaman detail buku dari kartu ulasan.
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
        builder: (context) => BookDetailPage(book: targetBook),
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

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Atas: Kembali, Semua Ulasan
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Semua Ulasan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Daftar Kartu Ulasan Tersimpan
                Expanded(
                  child: state.reviews.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.rate_review_outlined,
                                  size: 44,
                                  color: secondaryTextColor,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada ulasan tersimpan.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: secondaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                          itemCount: state.reviews.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final review = state.reviews[index];
                            final chapterLabel =
                                extractChapterLabel(review.content, index);
                            final bodyText = extractBodyText(review.content);
                            final badgeBg = getBadgeBgColor(index, isDark);
                            final badgeText = getBadgeTextColor(index, isDark);

                            return Card(
                              color: cardColor,
                              elevation: 0,
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(color: borderColor),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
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
                                                  fontSize: 11,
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
                                            color: secondaryTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      review.bookTitle,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      bodyText,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: secondaryTextColor,
                                        height: 1.45,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        IconButton(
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

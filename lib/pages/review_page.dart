import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../state/catalog_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';
import 'read_book_page.dart';
import 'write_review_page.dart';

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
    Book? matchedById;
    Book? matchedByTitle;
    for (final book in catalogBooks) {
      if (book.id == review.bookId) {
        matchedById = book;
        break;
      }
      if (matchedByTitle == null && book.title == review.bookTitle) {
        matchedByTitle = book;
      }
    }
    final targetBook = matchedById ??
        matchedByTitle ??
        Book(
          id: review.bookId,
          title: review.bookTitle,
          author: 'Penulis Referensi',
        );
    final chapterIndex = extractChapterIndex(review.content);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadBookPage(
          book: targetBook,
          showUserReviews: true,
          autoTrackReading: false,
          initialChapterIndex: chapterIndex,
        ),
      ),
    );
  }

  // Mengambil indeks bab (Bab 1 -> 0, Bab 2 -> 1, dst.) dari label/isi ulasan.
  int? extractChapterIndex(String content) {
    String source = content;
    if (content.startsWith('[') && content.contains(']')) {
      final endIndex = content.indexOf(']');
      if (endIndex > 1) {
        source = content.substring(1, endIndex);
      }
    }
    final match = RegExp(
      r'bab\s+(\d+)',
      caseSensitive: false,
    ).firstMatch(source);
    if (match == null) return null;
    final chapterNumber = int.tryParse(match.group(1) ?? '');
    if (chapterNumber == null || chapterNumber < 1) return null;
    return chapterNumber - 1;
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

  // Mengirim ulang seluruh draf ulasan lokal yang belum tersinkron ke server.
  Future<void> syncReviews(ReviewState state) async {
    final beforePending = state.pendingCount;
    final syncedCount = await state.syncPendingReviews();
    if (!mounted) return;

    String message;
    if (beforePending == 0) {
      message = 'Semua ulasan sudah tersinkron.';
    } else if (syncedCount > 0) {
      message = '$syncedCount draf ulasan berhasil disinkronkan.';
    } else {
      message = 'Gagal menyinkronkan draf. Periksa koneksi internet Anda.';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Membuka halaman edit untuk memperbarui ulasan yang sudah tersimpan.
  void editReview(BookReview review) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WriteReviewPage(editingReview: review),
      ),
    );
  }

  // Menampilkan dialog konfirmasi sebelum menghapus ulasan dari SQLite dan daftar.
  Future<void> confirmDeleteReview(BookReview review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Ulasan'),
        content: Text(
          'Yakin ingin menghapus ulasan untuk "${review.bookTitle}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await context.read<ReviewState>().deleteReview(review.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ulasan berhasil dihapus.')),
    );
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
            return StreamBuilder<List<BookReview>>(
              stream: state.cloudStream,
              initialData: state.reviews,
              builder: (context, snapshot) {
                List<BookReview> allReviews;
                if (state.cloudStream != null && snapshot.hasData) {
                  final cloudReviews = snapshot.data!;
                  final cloudIds = cloudReviews.map((r) => r.id).toSet();
                  final unsyncedLocal = state.reviews.where(
                    (r) => !r.isSynced && !cloudIds.contains(r.id),
                  );
                  allReviews = [...unsyncedLocal, ...cloudReviews];
                } else {
                  allReviews = state.reviews;
                }

                final displayedReviews = widget.initialBook != null
                    ? allReviews
                        .where((r) => r.bookId == widget.initialBook!.id)
                        .toList()
                    : allReviews;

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
                      const SizedBox(width: 8),
                      TextButton.icon(
                        key: const Key('review_sync_button'),
                        onPressed:
                            state.isSyncing ? null : () => syncReviews(state),
                        style: TextButton.styleFrom(
                          backgroundColor: buttonBgColor,
                          foregroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: state.isSyncing
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: primaryColor,
                                ),
                              )
                            : const Icon(Icons.sync_rounded, size: 18),
                        label: Text(
                          state.pendingCount > 0
                              ? 'Sync (${state.pendingCount})'
                              : 'Sync',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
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

                                    // Status sinkronisasi, aksi edit/hapus, dan tautan baca buku
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              review.isSynced
                                                  ? Icons.cloud_done_outlined
                                                  : Icons.cloud_off_outlined,
                                              size: 14,
                                              color: review.isSynced
                                                  ? primaryColor
                                                  : secondaryTextColor,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              review.isSynced
                                                  ? 'Terkirim'
                                                  : 'Draf lokal',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: review.isSynced
                                                    ? primaryColor
                                                    : secondaryTextColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        IconButton(
                                          key: Key('review_edit_${review.id}'),
                                          tooltip: 'Edit ulasan',
                                          onPressed: () => editReview(review),
                                          style: IconButton.styleFrom(
                                            backgroundColor: buttonBgColor,
                                            foregroundColor: primaryColor,
                                            minimumSize: const Size(34, 34),
                                            padding: EdgeInsets.zero,
                                          ),
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 16,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          key: Key(
                                            'review_delete_${review.id}',
                                          ),
                                          tooltip: 'Hapus ulasan',
                                          onPressed: () =>
                                              confirmDeleteReview(review),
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
                                            tapTargetSize: MaterialTapTargetSize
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
            );
          },
        ),
      ),
    );
  }
}

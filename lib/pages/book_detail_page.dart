import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/reading_item.dart';
import '../state/reading_list_state.dart';
import '../utils/app_colors.dart';
import 'read_book_page.dart';
import 'write_review_page.dart';

/// Halaman detail buku yang menerima passing data berupa object model [Book].
class BookDetailPage extends StatefulWidget {
  const BookDetailPage({super.key, required this.book});

  final Book book;

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  // Memperbarui status bacaan secara langsung di ReadingListState.
  void updateStatus(String status) {
    context.read<ReadingListState>().saveBook(widget.book, status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Status bacaan diubah menjadi "${ReadingStatus.labelOf(status)}".',
        ),
      ),
    );
  }

  // Menyimpan buku ke Riwayat Bacaan dengan status awal Ingin Dibaca.
  void saveAsInginDibaca() {
    context
        .read<ReadingListState>()
        .saveBook(widget.book, ReadingStatus.inginDibaca);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${widget.book.title}" disimpan ke Riwayat Bacaan (Ingin Dibaca).',
        ),
      ),
    );
  }

  // Menampilkan dialog konfirmasi sebelum menghapus buku dari Daftar Bacaan.
  void confirmRemoveBook() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: Text('Hapus "${widget.book.title}" dari Daftar Bacaan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              context.read<ReadingListState>().removeBook(widget.book.id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Buku dihapus dari daftar bacaan.'),
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // Berpindah ke halaman Baca Buku (otomatis memperbarui status bacaan).
  void openReadBookPage({bool restartFromBeginning = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadBookPage(
          book: widget.book,
          restartFromBeginning: restartFromBeginning,
        ),
      ),
    );
  }

  // Berpindah ke halaman Tulis Ulasan sambil mengirim data buku yang dipilih.
  void openReviewPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WriteReviewPage(initialBook: widget.book),
      ),
    );
  }

  // Menentukan kategori buku sederhana berdasarkan judul.
  String getBookCategory(Book book) {
    final lowerTitle = book.title.toLowerCase();
    if (lowerTitle.contains('basis data') || lowerTitle.contains('sql')) {
      return 'Basis Data';
    }
    if (lowerTitle.contains('rekayasa') ||
        lowerTitle.contains('clean code') ||
        lowerTitle.contains('rpl')) {
      return 'RPL';
    }
    if (lowerTitle.contains('jaringan') || lowerTitle.contains('network')) {
      return 'Jaringan';
    }
    return 'Informatika';
  }

  Color getCategoryBgColor(String category, bool isDark) {
    switch (category) {
      case 'Basis Data':
        return isDark ? AppColors.darkLavenderBlush : AppColors.lavenderBlush;
      case 'RPL':
        return isDark ? AppColors.darkPeachCoral : AppColors.peachCoral;
      case 'Jaringan':
        return isDark ? AppColors.darkMintGreen : AppColors.mintGreen;
      default:
        return isDark ? AppColors.darkSkyBlue : AppColors.skyBlue;
    }
  }

  Color getCategoryTextColor(String category, bool isDark) {
    switch (category) {
      case 'Basis Data':
        return isDark
            ? AppColors.darkOnLavenderBlush
            : AppColors.onLavenderBlush;
      case 'RPL':
        return isDark ? AppColors.darkOnPeachCoral : AppColors.onPeachCoral;
      case 'Jaringan':
        return isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;
      default:
        return isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
    }
  }

  // Deskripsi singkat sementara karena model Book belum menyimpan field sinopsis.
  String getBookDescription(String category) {
    switch (category) {
      case 'Basis Data':
        return 'Membahas perancangan skema relasional, normalisasi, bahasa SQL, serta pengelolaan transaksi basis data sebagai referensi perkuliahan.';
      case 'RPL':
        return 'Membahas prinsip rekayasa perangkat lunak, arsitektur kode yang bersih, pengujian, dan pemeliharaan sistem secara terstruktur.';
      case 'Jaringan':
        return 'Membahas konsep dasar jaringan komputer, protokol komunikasi, pengalamatan IP, serta keamanan pengiriman data.';
      default:
        return 'Membahas konsep fundamental informatika, pemrograman, algoritma, dan struktur data sebagai referensi kuliah mahasiswa.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final savedItem = context.select<ReadingListState, ReadingItem?>(
      (state) => state.findByBookId(widget.book.id),
    );

    final category = getBookCategory(widget.book);
    final categoryBg = getCategoryBgColor(category, isDark);
    final categoryText = getCategoryTextColor(category, isDark);

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final tabActiveColor =
        isDark ? AppColors.darkTabActive : AppColors.primaryContainer;
    final tabActiveTextColor =
        isDark ? AppColors.darkTabActiveText : AppColors.onPrimaryContainer;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final statusActiveBg =
        isDark ? AppColors.darkButterYellow : AppColors.butterYellow;
    final statusActiveText =
        isDark ? AppColors.darkOnButterYellow : AppColors.onButterYellow;
    final mintBg = isDark ? AppColors.darkMintGreen : AppColors.mintGreen;
    final mintText = isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final onPrimaryColor =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final errorColor = isDark ? AppColors.darkError : AppColors.error;
    final errorBgColor =
        isDark ? AppColors.darkErrorContainer : AppColors.errorContainer;

    final activeStatus = savedItem?.status ?? ReadingStatus.inginDibaca;
    final hasStartedReading = savedItem != null &&
        (savedItem.status == ReadingStatus.sedangDibaca ||
            savedItem.status == ReadingStatus.selesai);

    final String primaryButtonLabel;
    if (savedItem?.status == ReadingStatus.sedangDibaca) {
      primaryButtonLabel = 'Lanjutkan Membaca';
    } else if (savedItem?.status == ReadingStatus.selesai) {
      primaryButtonLabel = 'Baca Ulang';
    } else {
      primaryButtonLabel = 'Mulai Membaca';
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // 1. Header Atas: Tombol Kembali & Judul Halaman
            Row(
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
                Text(
                  'Detail Buku',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 2. Informasi Utama Buku (tanpa gambar sampul buku)
            Text(
              widget.book.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: textColor,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.book.author,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: secondaryTextColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Terbit ${widget.book.publishYear ?? '-'}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: secondaryTextColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: categoryBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: categoryText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: mintBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        savedItem != null
                            ? Icons.offline_pin_outlined
                            : Icons.menu_book_outlined,
                        size: 14,
                        color: mintText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        savedItem != null
                            ? 'Tersimpan Offline'
                            : 'Tersedia di Katalog',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: mintText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Kartu Status Daftar Bacaan
            Card(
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Status Daftar Bacaan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tiga tombol kapsul pilihan status bacaan
                    Row(
                      children: [
                        _StatusPillOption(
                          label: ReadingStatus.labelOf(
                            ReadingStatus.inginDibaca,
                          ),
                          selected: savedItem != null &&
                              activeStatus == ReadingStatus.inginDibaca,
                          activeBgColor: statusActiveBg,
                          activeTextColor: statusActiveText,
                          inactiveBgColor: backgroundColor,
                          inactiveTextColor: secondaryTextColor,
                          borderColor: borderColor,
                          onPressed: () =>
                              updateStatus(ReadingStatus.inginDibaca),
                        ),
                        const SizedBox(width: 8),
                        _StatusPillOption(
                          label: ReadingStatus.labelOf(
                            ReadingStatus.sedangDibaca,
                          ),
                          selected: savedItem != null &&
                              activeStatus == ReadingStatus.sedangDibaca,
                          activeBgColor: statusActiveBg,
                          activeTextColor: statusActiveText,
                          inactiveBgColor: backgroundColor,
                          inactiveTextColor: secondaryTextColor,
                          borderColor: borderColor,
                          onPressed: () =>
                              updateStatus(ReadingStatus.sedangDibaca),
                        ),
                        const SizedBox(width: 8),
                        _StatusPillOption(
                          label: ReadingStatus.labelOf(ReadingStatus.selesai),
                          selected: savedItem != null &&
                              activeStatus == ReadingStatus.selesai,
                          activeBgColor: statusActiveBg,
                          activeTextColor: statusActiveText,
                          inactiveBgColor: backgroundColor,
                          inactiveTextColor: secondaryTextColor,
                          borderColor: borderColor,
                          onPressed: () => updateStatus(ReadingStatus.selesai),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Tombol aksi utama (Mulai / Lanjutkan Membaca / Baca Ulang)
                    FilledButton.icon(
                      key: const Key('detail_save_status'),
                      onPressed: () => openReadBookPage(
                        restartFromBeginning:
                            savedItem?.status == ReadingStatus.selesai,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: onPrimaryColor,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: Text(
                        primaryButtonLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Baris status tersimpan & tombol hapus
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: savedItem == null
                                ? saveAsInginDibaca
                                : () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Tersimpan di Riwayat Bacaan (${ReadingStatus.labelOf(savedItem.status)}).',
                                        ),
                                      ),
                                    );
                                  },
                            style: TextButton.styleFrom(
                              backgroundColor: tabActiveColor,
                              foregroundColor: tabActiveTextColor,
                              minimumSize: const Size(0, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            icon: Icon(
                              savedItem != null
                                  ? Icons.bookmark_added_outlined
                                  : Icons.bookmark_add_outlined,
                              size: 18,
                            ),
                            label: Text(
                              savedItem != null
                                  ? 'Tersimpan di Riwayat'
                                  : 'Simpan ke Riwayat',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (savedItem != null) ...[
                          const SizedBox(width: 10),
                          IconButton(
                            key: const Key('detail_remove_book'),
                            tooltip: 'Hapus dari daftar bacaan',
                            onPressed: confirmRemoveBook,
                            style: IconButton.styleFrom(
                              backgroundColor: errorBgColor,
                              foregroundColor: errorColor,
                              minimumSize: const Size(44, 44),
                              padding: EdgeInsets.zero,
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 4. Kartu Tentang Buku
            Card(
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
                    Text(
                      'Tentang Buku',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      getBookDescription(category),
                      style: TextStyle(
                        fontSize: 14,
                        color: secondaryTextColor,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _InfoTag(
                            label: '6 Bab',
                            bgColor: buttonBgColor,
                            textColor: secondaryTextColor,
                          ),
                          const SizedBox(width: 8),
                          _InfoTag(
                            label: 'Referensi Kuliah',
                            bgColor: buttonBgColor,
                            textColor: secondaryTextColor,
                          ),
                          const SizedBox(width: 8),
                          _InfoTag(
                            label: 'Bahasa Indonesia',
                            bgColor: buttonBgColor,
                            textColor: secondaryTextColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 5. Tombol Buat Ulasan -> aktif hanya jika buku sudah mulai/selesai dibaca
            FilledButton.icon(
              key: const Key('detail_write_review'),
              onPressed: hasStartedReading ? openReviewPage : null,
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: onPrimaryColor,
                disabledBackgroundColor: buttonBgColor,
                disabledForegroundColor: secondaryTextColor,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: const Icon(Icons.edit_note_rounded, size: 20),
              label: const Text(
                'Buat Ulasan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (!hasStartedReading) ...[
              const SizedBox(height: 8),
              Text(
                'Mulai membaca buku ini terlebih dahulu untuk membuat ulasan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Tombol kapsul pilihan status bacaan pada bagian Status Daftar Bacaan.
class _StatusPillOption extends StatelessWidget {
  const _StatusPillOption({
    required this.label,
    required this.selected,
    required this.activeBgColor,
    required this.activeTextColor,
    required this.inactiveBgColor,
    required this.inactiveTextColor,
    required this.borderColor,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final Color activeBgColor;
  final Color activeTextColor;
  final Color inactiveBgColor;
  final Color inactiveTextColor;
  final Color borderColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: selected ? activeBgColor : inactiveBgColor,
          foregroundColor: selected ? activeTextColor : inactiveTextColor,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: selected ? BorderSide.none : BorderSide(color: borderColor),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            height: 1.15,
          ),
        ),
      ),
    );
  }
}

// Badge info kecil pada kartu Tentang Buku.
class _InfoTag extends StatelessWidget {
  const _InfoTag({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  final String label;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}

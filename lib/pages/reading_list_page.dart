import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_item.dart';
import '../state/reading_list_state.dart';
import '../state/theme_state.dart';
import '../utils/app_colors.dart';
import 'book_detail_page.dart';
import 'review_page.dart';

/// Tab 2: Halaman daftar bacaan pribadi dengan ringkasan dan filter status bacaan.
class ReadingListPage extends StatelessWidget {
  const ReadingListPage({super.key});

  // Membuka halaman detail buku dengan mengirim objek Book.
  void openDetail(BuildContext context, ReadingItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailPage(book: item.toBook()),
      ),
    );
  }

  // Membuka halaman catatan/ulasan untuk buku yang sudah selesai dibaca.
  void openReview(BuildContext context, ReadingItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewPage(initialBook: item.toBook()),
      ),
    );
  }

  // Menampilkan dialog konfirmasi sebelum menghapus buku dari daftar bacaan.
  void confirmDelete(
    BuildContext context,
    ReadingListState state,
    ReadingItem item,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: Text('Hapus "${item.title}" dari Daftar Bacaan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              state.removeBook(item.bookId);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${item.title} dihapus dari Daftar Bacaan.'),
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Color getStatusBgColor(String status, bool isDark) {
    switch (status) {
      case ReadingStatus.sedangDibaca:
        return isDark ? AppColors.darkButterYellow : AppColors.butterYellow;
      case ReadingStatus.selesai:
        return isDark ? AppColors.darkMintGreen : AppColors.mintGreen;
      case ReadingStatus.inginDibaca:
      default:
        return isDark ? AppColors.darkSkyBlue : AppColors.skyBlue;
    }
  }

  Color getStatusTextColor(String status, bool isDark) {
    switch (status) {
      case ReadingStatus.sedangDibaca:
        return isDark ? AppColors.darkOnButterYellow : AppColors.onButterYellow;
      case ReadingStatus.selesai:
        return isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;
      case ReadingStatus.inginDibaca:
      default:
        return isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
    final syncColor = isDark ? AppColors.darkSyncGreen : AppColors.syncGreen;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final errorColor = isDark ? AppColors.darkError : AppColors.error;
    final errorBgColor =
        isDark ? AppColors.darkErrorContainer : AppColors.errorContainer;

    final filterOrder = const [
      ReadingStatus.sedangDibaca,
      ReadingStatus.inginDibaca,
      ReadingStatus.selesai,
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Consumer<ReadingListState>(
          builder: (context, state, child) {
            final items = state.filteredItems;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Atas: Ikon Bacaanku, Status Sinkron, Tema, Notifikasi, Logo ITH
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Riwayat Bacaan',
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
                      const SizedBox(width: 8),
                      // Tombol ganti tema terang / gelap
                      IconButton(
                        tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
                        onPressed: () {
                          context.read<ThemeState>().setDarkMode(!isDark);
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: buttonBgColor,
                          foregroundColor: textColor,
                          minimumSize: const Size(40, 40),
                          padding: EdgeInsets.zero,
                        ),
                        icon: Icon(
                          isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Tombol notifikasi memakai Badge (Modul 2-12)
                      IconButton(
                        tooltip: 'Notifikasi',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Belum ada notifikasi pengingat membaca.',
                              ),
                            ),
                          );
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: buttonBgColor,
                          foregroundColor: textColor,
                          minimumSize: const Size(40, 40),
                          padding: EdgeInsets.zero,
                        ),
                        icon: Badge(
                          smallSize: 8,
                          backgroundColor: primaryColor,
                          child: const Icon(
                            Icons.notifications_outlined,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Logo kampus ITHbulat.png memakai CircleAvatar (Modul 2-12)
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: borderColor),
                        ),
                        child: const CircleAvatar(
                          radius: 17,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              AssetImage('assets/images/ITHbulat.png'),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Tiga Kartu Ringkasan Status Bacaan
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _StatusSummaryCard(
                        label: 'Sedang\nDibaca',
                        count: state.countByStatus(ReadingStatus.sedangDibaca),
                        bgColor: isDark
                            ? AppColors.darkButterYellow
                            : AppColors.butterYellow,
                        countColor: textColor,
                        labelColor: isDark
                            ? AppColors.darkOnButterYellow
                            : AppColors.onButterYellow,
                      ),
                      const SizedBox(width: 10),
                      _StatusSummaryCard(
                        label: 'Ingin Dibaca',
                        count: state.countByStatus(ReadingStatus.inginDibaca),
                        bgColor: isDark
                            ? AppColors.darkSkyBlue
                            : AppColors.skyBlue,
                        countColor: textColor,
                        labelColor: isDark
                            ? AppColors.darkOnSkyBlue
                            : AppColors.onSkyBlue,
                      ),
                      const SizedBox(width: 10),
                      _StatusSummaryCard(
                        label: 'Selesai',
                        count: state.countByStatus(ReadingStatus.selesai),
                        bgColor: isDark
                            ? AppColors.darkMintGreen
                            : AppColors.mintGreen,
                        countColor: textColor,
                        labelColor: isDark
                            ? AppColors.darkOnMintGreen
                            : AppColors.onMintGreen,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Tombol Filter Status Horizontal
                SizedBox(
                  height: 40,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterPillButton(
                        label: 'Semua (${state.totalCount})',
                        selected:
                            state.selectedStatus == ReadingListState.statusSemua,
                        activeBgColor: tabActiveColor,
                        activeTextColor: tabActiveTextColor,
                        inactiveBgColor: cardColor,
                        inactiveTextColor: secondaryTextColor,
                        borderColor: borderColor,
                        onPressed: () {
                          state.setSelectedStatus(ReadingListState.statusSemua);
                        },
                      ),
                      const SizedBox(width: 8),
                      ...filterOrder.map(
                        (status) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterPillButton(
                            label: ReadingStatus.labelOf(status),
                            selected: state.selectedStatus == status,
                            activeBgColor: tabActiveColor,
                            activeTextColor: tabActiveTextColor,
                            inactiveBgColor: cardColor,
                            inactiveTextColor: secondaryTextColor,
                            borderColor: borderColor,
                            onPressed: () => state.setSelectedStatus(status),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4. Daftar Buku Bacaan (tanpa gambar sampul buku)
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.bookmarks_outlined,
                                  size: 44,
                                  color: secondaryTextColor,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada buku pada kategori ini.',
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
                          itemCount: items.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return _ReadingBookCard(
                              item: item,
                              cardColor: cardColor,
                              borderColor: borderColor,
                              textColor: textColor,
                              secondaryTextColor: secondaryTextColor,
                              statusBgColor:
                                  getStatusBgColor(item.status, isDark),
                              statusTextColor:
                                  getStatusTextColor(item.status, isDark),
                              syncColor: syncColor,
                              actionBgColor:
                                  item.status == ReadingStatus.selesai
                                      ? buttonBgColor
                                      : tabActiveColor,
                              actionTextColor:
                                  item.status == ReadingStatus.selesai
                                      ? textColor
                                      : tabActiveTextColor,
                              errorColor: errorColor,
                              errorBgColor: errorBgColor,
                              onTap: () => openDetail(context, item),
                              onActionPressed: () {
                                if (item.status == ReadingStatus.sedangDibaca) {
                                  state.updateStatus(
                                    item.bookId,
                                    ReadingStatus.selesai,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '"${item.title}" dipindahkan ke Selesai.',
                                      ),
                                    ),
                                  );
                                } else if (item.status ==
                                    ReadingStatus.inginDibaca) {
                                  state.updateStatus(
                                    item.bookId,
                                    ReadingStatus.sedangDibaca,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Mulai membaca "${item.title}".',
                                      ),
                                    ),
                                  );
                                } else {
                                  openReview(context, item);
                                }
                              },
                              onDeletePressed: () =>
                                  confirmDelete(context, state, item),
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

// Kartu ringkasan jumlah buku untuk masing-masing status bacaan.
class _StatusSummaryCard extends StatelessWidget {
  const _StatusSummaryCard({
    required this.label,
    required this.count,
    required this.bgColor,
    required this.countColor,
    required this.labelColor,
  });

  final String label;
  final int count;
  final Color bgColor;
  final Color countColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 88,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: countColor,
                height: 1.1,
              ),
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: labelColor,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Tombol kapsul untuk memfilter daftar bacaan berdasarkan status.
class _FilterPillButton extends StatelessWidget {
  const _FilterPillButton({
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
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: selected ? activeBgColor : inactiveBgColor,
        foregroundColor: selected ? activeTextColor : inactiveTextColor,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        minimumSize: const Size(0, 38),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: selected ? BorderSide.none : BorderSide(color: borderColor),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

// Kartu buku di halaman Bacaanku (tanpa gambar sampul buku).
class _ReadingBookCard extends StatelessWidget {
  const _ReadingBookCard({
    required this.item,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.statusBgColor,
    required this.statusTextColor,
    required this.syncColor,
    required this.actionBgColor,
    required this.actionTextColor,
    required this.errorColor,
    required this.errorBgColor,
    required this.onTap,
    required this.onActionPressed,
    required this.onDeletePressed,
  });

  final ReadingItem item;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color statusBgColor;
  final Color statusTextColor;
  final Color syncColor;
  final Color actionBgColor;
  final Color actionTextColor;
  final Color errorColor;
  final Color errorBgColor;
  final VoidCallback onTap;
  final VoidCallback onActionPressed;
  final VoidCallback onDeletePressed;

  IconData get actionIcon {
    if (item.status == ReadingStatus.sedangDibaca) {
      return Icons.swap_horiz_rounded;
    }
    if (item.status == ReadingStatus.inginDibaca) {
      return Icons.play_arrow_rounded;
    }
    return Icons.rate_review_outlined;
  }

  String get actionLabel {
    if (item.status == ReadingStatus.sedangDibaca) {
      return 'Pindah ke Selesai';
    }
    if (item.status == ReadingStatus.inginDibaca) {
      return 'Mulai Baca';
    }
    return 'Lihat Catatan';
  }

  @override
  Widget build(BuildContext context) {
    final subtitleText =
        '${item.author}${item.publishYear != null ? ' • ${item.publishYear}' : ''}';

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
            // Baris atas: Badge status bacaan & ikon status sinkronisasi
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    ReadingStatus.labelOf(item.status),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusTextColor,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  item.isSynced
                      ? Icons.check_circle_outline_rounded
                      : Icons.cloud_outlined,
                  size: 18,
                  color: item.isSynced ? syncColor : secondaryTextColor,
                ),
              ],
            ),

            // Judul & penulis buku memakai ListTile agar bisa diketuk ke Detail Buku
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: onTap,
              title: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  subtitleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryTextColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 6),

            // Baris bawah: Tombol aksi pindah status/catatan & tombol hapus
            Row(
              children: [
                TextButton.icon(
                  onPressed: onActionPressed,
                  style: TextButton.styleFrom(
                    backgroundColor: actionBgColor,
                    foregroundColor: actionTextColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: Icon(actionIcon, size: 16),
                  label: Text(
                    actionLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Hapus buku',
                  onPressed: onDeletePressed,
                  style: IconButton.styleFrom(
                    backgroundColor: errorBgColor,
                    foregroundColor: errorColor,
                    minimumSize: const Size(38, 38),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_item.dart';
import '../services/messaging_service.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import '../state/theme_state.dart';
import '../utils/app_colors.dart';
import 'notification_page.dart';
import 'read_book_page.dart';

/// Tab 2: Halaman daftar bacaan pribadi dengan filter status bacaan.
class ReadingListPage extends StatelessWidget {
  const ReadingListPage({super.key});

  // Membuka halaman Baca Buku (otomatis memperbarui status jika belum Selesai).
  void openReadBook(BuildContext context, ReadingItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadBookPage(book: item.toBook()),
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
    final errorColor = isDark ? AppColors.darkError : AppColors.error;
    final lastSeenNotificationAt = context.select<ThemeState, DateTime>(
      (s) => s.lastSeenNotificationAt,
    );
    final clearedNotificationsAt = context.select<ThemeState, DateTime?>(
      (s) => s.clearedNotificationsAt,
    );
    final readingItems = context.watch<ReadingListState>().allItems;
    final reviews = context.watch<ReviewState>().reviews;
    final pushMessages = context.watch<MessagingService>().receivedMessages;
    final hasUnreadNotification = NotificationPage.hasUnread(
      lastSeenAt: lastSeenNotificationAt,
      readingItems: readingItems,
      reviews: reviews,
      pushMessages: pushMessages,
      clearedAt: clearedNotificationsAt,
    );
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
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
            return StreamBuilder<List<ReadingItem>>(
              stream: state.cloudStream,
              initialData: state.allItems,
              builder: (context, snapshot) {
                final allItems =
                    (state.cloudStream != null && snapshot.hasData)
                        ? snapshot.data!
                        : state.allItems;
                final items = state.selectedStatus == ReadingListState.statusSemua
                    ? allItems
                    : allItems
                        .where((item) => item.status == state.selectedStatus)
                        .toList();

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
                      // Tombol notifikasi memakai Badge (Modul 2-12)
                      IconButton(
                        tooltip: 'Notifikasi',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationPage(),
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
                          isLabelVisible: hasUnreadNotification,
                          smallSize: 8,
                          backgroundColor: errorColor,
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
                
                // 3. Tombol Filter Status Horizontal
                SizedBox(
                  height: 40,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterPillButton(
                        label: 'Semua (${allItems.length})',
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
                              errorColor: errorColor,
                              errorBgColor: errorBgColor,
                              onTap: () => openReadBook(context, item),
                              onDeletePressed: () =>
                                  confirmDelete(context, state, item),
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

// Kartu buku di halaman Riwayat Bacaan (ketuk untuk langsung membaca buku).
class _ReadingBookCard extends StatelessWidget {
  const _ReadingBookCard({
    required this.item,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.statusBgColor,
    required this.statusTextColor,
    required this.errorColor,
    required this.errorBgColor,
    required this.onTap,
    required this.onDeletePressed,
  });

  final ReadingItem item;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color statusBgColor;
  final Color statusTextColor;
  final Color errorColor;
  final Color errorBgColor;
  final VoidCallback onTap;
  final VoidCallback onDeletePressed;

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
            // Baris atas: Badge status bacaan & tombol hapus buku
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
                IconButton(
                  tooltip: 'Hapus buku',
                  onPressed: onDeletePressed,
                  style: IconButton.styleFrom(
                    backgroundColor: errorBgColor,
                    foregroundColor: errorColor,
                    minimumSize: const Size(36, 36),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                ),
              ],
            ),

            // Judul & penulis buku memakai ListTile yang mengarah langsung ke Baca Buku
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
          ],
        ),
      ),
    );
  }
}

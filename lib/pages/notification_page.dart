import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_item.dart';
import '../services/messaging_service.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';

/// Halaman notifikasi aktivitas: buku disimpan ke riwayat dan ulasan ditambahkan.
class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  String formatShortDate(DateTime date) {
    const months = [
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
    return '${date.day} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final readingItems = context.watch<ReadingListState>().allItems;
    final reviews = context.watch<ReviewState>().reviews;
    final pushMessages = context.watch<MessagingService>().receivedMessages;

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final secondaryLabelColor =
        isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
    final tertiaryLabelColor =
        isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final blueBg = isDark ? AppColors.darkSkyBlue : AppColors.skyBlue;
    final blueFg = isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
    final greenBg = isDark ? AppColors.darkMintGreen : AppColors.mintGreen;
    final greenFg = isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;

    final primaryBg =
        isDark ? AppColors.darkTabActive : AppColors.primaryContainer;
    final primaryFg = isDark ? AppColors.darkPrimary : AppColors.primary;

    final notifications = <_NotificationItem>[
      ...pushMessages.map(
        (msg) => _NotificationItem(
          category: 'Notifikasi Push (${msg.source})',
          timeLabel: formatShortDate(msg.receivedAt),
          timestamp: msg.receivedAt,
          title: msg.title,
          description: msg.body,
          icon: Icons.notifications_active_rounded,
          iconBgColor: primaryBg,
          iconColor: primaryFg,
          categoryColor: primaryFg,
        ),
      ),
      ...readingItems.map(
        (item) => _NotificationItem(
          category: 'Riwayat Bacaan',
          timeLabel: formatShortDate(item.updatedAt),
          timestamp: item.updatedAt,
          title: 'Buku disimpan ke Riwayat Bacaan',
          description:
              '"${item.title}" telah disimpan ke riwayat bacaan sebagai bacaan offline (${ReadingStatus.labelOf(item.status)}).',
          icon: Icons.bookmark_added_rounded,
          iconBgColor: blueBg,
          iconColor: blueFg,
          categoryColor: secondaryLabelColor,
        ),
      ),
      ...reviews.map(
        (review) => _NotificationItem(
          category: 'Ulasan Ditambahkan',
          timeLabel: formatShortDate(review.createdAt),
          timestamp: review.createdAt,
          title: 'Berhasil menambahkan ulasan',
          description:
              'Ulasan untuk buku "${review.bookTitle}" berhasil ditambahkan.',
          icon: Icons.rate_review_rounded,
          iconBgColor: greenBg,
          iconColor: greenFg,
          categoryColor: tertiaryLabelColor,
        ),
      ),
    ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header Atas: Tombol Kembali & Judul "Notifikasi"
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
                    child: Text(
                      'Notifikasi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Daftar Kartu Notifikasi Aktivitas
            Expanded(
              child: notifications.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 44,
                              color: secondaryTextColor,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Belum ada notifikasi aktivitas.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: secondaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: notifications.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = notifications[index];

                        return Card(
                          color: cardColor,
                          elevation: 0,
                          margin: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: index == 0
                                ? BorderSide(color: borderColor)
                                : BorderSide.none,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: item.iconBgColor,
                                  child: Icon(
                                    item.icon,
                                    size: 20,
                                    color: item.iconColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.category,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: item.categoryColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            item.timeLabel,
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: secondaryTextColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: textColor,
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.description,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 13,
                                          color: secondaryTextColor,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// Model data sederhana untuk setiap item kartu notifikasi.
class _NotificationItem {
  const _NotificationItem({
    required this.category,
    required this.timeLabel,
    required this.timestamp,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.categoryColor,
  });

  final String category;
  final String timeLabel;
  final DateTime timestamp;
  final String title;
  final String description;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final Color categoryColor;
}

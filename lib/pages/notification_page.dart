import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book_review.dart';
import '../models/reading_item.dart';
import '../services/messaging_service.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import '../state/theme_state.dart';
import '../utils/app_colors.dart';

/// Halaman notifikasi aktivitas: buku disimpan ke riwayat dan ulasan ditambahkan.
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  /// Mencari waktu aktivitas terbaru dari bacaan, ulasan, dan pesan push.
  static DateTime? latestActivityTime({
    required List<ReadingItem> readingItems,
    required List<BookReview> reviews,
    required List<PushMessage> pushMessages,
    DateTime? clearedAt,
  }) {
    DateTime? latest;
    void consider(DateTime time) {
      if (clearedAt != null && !time.isAfter(clearedAt)) return;
      if (latest == null || time.isAfter(latest!)) {
        latest = time;
      }
    }

    for (final msg in pushMessages) {
      consider(msg.receivedAt);
    }
    for (final item in readingItems) {
      consider(item.updatedAt);
    }
    for (final review in reviews) {
      consider(review.createdAt);
    }
    return latest;
  }

  /// Bernilai true hanya jika ada aktivitas baru setelah notifikasi terakhir dilihat.
  static bool hasUnread({
    required DateTime lastSeenAt,
    required List<ReadingItem> readingItems,
    required List<BookReview> reviews,
    required List<PushMessage> pushMessages,
    DateTime? clearedAt,
  }) {
    final latest = latestActivityTime(
      readingItems: readingItems,
      reviews: reviews,
      pushMessages: pushMessages,
      clearedAt: clearedAt,
    );
    if (latest == null) return false;
    return latest.isAfter(lastSeenAt);
  }

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  late DateTime _seenSnapshot;
  final Set<String> _tappedIds = {};
  bool _didMarkSeen = false;

  @override
  void initState() {
    super.initState();
    _seenSnapshot = context.read<ThemeState>().lastSeenNotificationAt;
  }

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

  void _markAllSeen(List<_NotificationItem> notifications) {
    if (_didMarkSeen || !mounted) return;
    _didMarkSeen = true;
    DateTime? latest;
    for (final item in notifications) {
      if (latest == null || item.timestamp.isAfter(latest)) {
        latest = item.timestamp;
      }
    }
    context.read<ThemeState>().markNotificationsSeen(latest);
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    List<_NotificationItem> notifications,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Semua Notifikasi'),
        content: const Text(
          'Semua riwayat notifikasi akan dibersihkan tanpa menghapus buku maupun ulasan Anda.',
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
    if (confirmed != true || !context.mounted) return;

    DateTime? latest;
    for (final item in notifications) {
      if (latest == null || item.timestamp.isAfter(latest)) {
        latest = item.timestamp;
      }
    }
    _didMarkSeen = true;
    context.read<MessagingService>().clearMessages();
    context.read<ThemeState>().clearNotifications(latest);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi berhasil dihapus.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final readingItems = context.watch<ReadingListState>().allItems;
    final reviews = context.watch<ReviewState>().reviews;
    final pushMessages = context.watch<MessagingService>().receivedMessages;
    final clearedAt = context.select<ThemeState, DateTime?>(
      (s) => s.clearedNotificationsAt,
    );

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

    final readTitleColor =
        isDark ? Colors.grey.shade500 : Colors.grey.shade600;
    final readBodyColor =
        isDark ? Colors.grey.shade600 : Colors.grey.shade500;
    final readIconBgColor =
        isDark ? AppColors.darkSurfaceContainerHigh : Colors.grey.shade300;
    final readIconColor =
        isDark ? Colors.grey.shade500 : Colors.grey.shade600;

    final blueBg = isDark ? AppColors.darkSkyBlue : AppColors.skyBlue;
    final blueFg = isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
    final greenBg = isDark ? AppColors.darkMintGreen : AppColors.mintGreen;
    final greenFg = isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;

    final primaryBg =
        isDark ? AppColors.darkTabActive : AppColors.primaryContainer;
    final primaryFg = isDark ? AppColors.darkPrimary : AppColors.primary;
    final errorColor = isDark ? AppColors.darkError : AppColors.error;
    final errorBgColor =
        isDark ? AppColors.darkErrorContainer : AppColors.errorContainer;

    final notifications = <_NotificationItem>[
      ...pushMessages
          .where((msg) => clearedAt == null || msg.receivedAt.isAfter(clearedAt))
          .map(
        (msg) => _NotificationItem(
          id: 'push_${msg.receivedAt.microsecondsSinceEpoch}',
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
      ...readingItems
          .where((item) => clearedAt == null || item.updatedAt.isAfter(clearedAt))
          .map(
        (item) => _NotificationItem(
          id: 'reading_${item.bookId}_${item.updatedAt.microsecondsSinceEpoch}',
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
      ...reviews
          .where((review) =>
              clearedAt == null || review.createdAt.isAfter(clearedAt))
          .map(
        (review) => _NotificationItem(
          id: 'review_${review.id}_${review.createdAt.microsecondsSinceEpoch}',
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

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _markAllSeen(notifications);
        }
      },
      child: Scaffold(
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
                      onPressed: () {
                        _markAllSeen(notifications);
                        Navigator.pop(context);
                      },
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
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Hapus semua notifikasi',
                      onPressed: notifications.isEmpty
                          ? null
                          : () => _confirmClearAll(context, notifications),
                      style: IconButton.styleFrom(
                        backgroundColor: errorBgColor,
                        foregroundColor: errorColor,
                        disabledBackgroundColor: buttonBgColor,
                        disabledForegroundColor:
                            secondaryTextColor.withValues(alpha: 0.5),
                        minimumSize: const Size(40, 40),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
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
                          final isRead = !item.timestamp.isAfter(_seenSnapshot) ||
                              _tappedIds.contains(item.id);

                          return Card(
                            color: cardColor,
                            elevation: 0,
                            margin: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide.none,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () {
                                if (!isRead) {
                                  setState(() {
                                    _tappedIds.add(item.id);
                                  });
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: isRead
                                          ? readIconBgColor
                                          : item.iconBgColor,
                                      child: Icon(
                                        item.icon,
                                        size: 20,
                                        color: isRead
                                            ? readIconColor
                                            : item.iconColor,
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: isRead
                                                        ? readBodyColor
                                                        : item.categoryColor,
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
                                                  color: isRead
                                                      ? readBodyColor
                                                      : secondaryTextColor,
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
                                              fontWeight: isRead
                                                  ? FontWeight.w500
                                                  : FontWeight.w700,
                                              color: isRead
                                                  ? readTitleColor
                                                  : textColor,
                                              height: 1.3,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.description,
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 13,
                                              color: isRead
                                                  ? readBodyColor
                                                  : secondaryTextColor,
                                              height: 1.45,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Model data sederhana untuk setiap item kartu notifikasi.
class _NotificationItem {
  const _NotificationItem({
    required this.id,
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

  final String id;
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

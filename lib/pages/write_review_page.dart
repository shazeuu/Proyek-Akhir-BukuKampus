import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../state/catalog_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';

/// Halaman khusus menulis atau mengedit ulasan buku.
class WriteReviewPage extends StatefulWidget {
  const WriteReviewPage({
    super.key,
    this.initialBook,
    this.initialChapter,
    this.editingReview,
  });

  final Book? initialBook;
  final String? initialChapter;
  final BookReview? editingReview;

  @override
  State<WriteReviewPage> createState() => _WriteReviewPageState();
}

class _WriteReviewPageState extends State<WriteReviewPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController contentController = TextEditingController();

  final List<String> chapterOptions = const [
    'Bab 1 • Pengantar',
    'Bab 2 • Konsep Dasar',
    'Bab 3 • Navigasi & Rekursi',
    'Bab 4 • Struktur Data Dasar',
    'Bab 5 • Graf & Algoritma',
    'Bab 6 • Rangkuman Akhir',
  ];

  String? selectedBookId;
  late String selectedChapter;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingReview;
    if (editing != null) {
      selectedBookId = editing.bookId;
      final parsedChapter = _extractChapter(editing.content);
      selectedChapter = parsedChapter ?? widget.initialChapter ?? chapterOptions[3];
      contentController.text = _extractBody(editing.content);
    } else {
      selectedBookId = widget.initialBook?.id;
      selectedChapter = widget.initialChapter ?? chapterOptions[3];
    }
  }

  String? _extractChapter(String content) {
    if (content.startsWith('[') && content.contains(']')) {
      final endIndex = content.indexOf(']');
      if (endIndex > 1) return content.substring(1, endIndex);
    }
    return null;
  }

  String _extractBody(String content) {
    if (content.startsWith('[') && content.contains(']')) {
      final endIndex = content.indexOf(']');
      if (endIndex > 1 && endIndex + 1 < content.length) {
        return content.substring(endIndex + 1).trim();
      }
    }
    return content;
  }

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  // Mengambil daftar pilihan buku dari CatalogState + buku awal/edit jika belum ada.
  List<Book> getBookOptions(List<Book> catalogBooks) {
    final options = List<Book>.of(catalogBooks);
    final editing = widget.editingReview;
    if (editing != null && !options.any((b) => b.id == editing.bookId)) {
      options.insert(
        0,
        Book(
          id: editing.bookId,
          title: editing.bookTitle,
          author: 'Penulis Referensi',
        ),
      );
    }
    final initial = widget.initialBook;
    if (initial != null && !options.any((b) => b.id == initial.id)) {
      options.insert(0, initial);
    }
    return options;
  }

  // Mengambil daftar pilihan bab + bab awal/edit jika ada.
  List<String> getChapterOptions() {
    final options = List<String>.of(chapterOptions);
    if (!options.contains(selectedChapter)) {
      options.insert(0, selectedChapter);
    }
    final initial = widget.initialChapter;
    if (initial != null && initial.isNotEmpty && !options.contains(initial)) {
      options.insert(0, initial);
    }
    return options;
  }

  // Menyimpan atau memperbarui ulasan ke ReviewState (SQLite + POST API).
  Future<void> submitReview(List<Book> bookOptions) async {
    if (isSubmitting) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (bookOptions.isEmpty) return;

    final chosenBook = bookOptions.firstWhere(
      (b) => b.id == selectedBookId,
      orElse: () => bookOptions.first,
    );

    final rawContent = contentController.text.trim();
    final fullContent = '[$selectedChapter]\n$rawContent';
    final editing = widget.editingReview;

    setState(() => isSubmitting = true);
    final reviewState = context.read<ReviewState>();
    final bool synced;
    if (editing != null) {
      synced = await reviewState.updateReview(
        id: editing.id,
        bookId: chosenBook.id,
        bookTitle: chosenBook.title,
        content: fullContent,
      );
    } else {
      synced = await reviewState.addReview(
        bookId: chosenBook.id,
        bookTitle: chosenBook.title,
        content: fullContent,
      );
    }
    if (!mounted) return;
    setState(() => isSubmitting = false);

    final message = editing != null
        ? (synced
            ? 'Perubahan ulasan disimpan dan dikirim ke server.'
            : 'Offline: perubahan ulasan disimpan sebagai draf lokal.')
        : (synced
            ? 'Ulasan berhasil disimpan dan dikirim ke server.'
            : 'Offline: ulasan disimpan sebagai draf lokal.');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catalogBooks = context.watch<CatalogState>().books;
    final bookOptions = getBookOptions(catalogBooks);
    final chapters = getChapterOptions();

    final activeBookId = (selectedBookId != null &&
            bookOptions.any((b) => b.id == selectedBookId))
        ? selectedBookId!
        : (bookOptions.isNotEmpty ? bookOptions.first.id : null);

    final activeChapter =
        chapters.contains(selectedChapter) ? selectedChapter : chapters.first;

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final inputBgColor = isDark ? AppColors.darkTabBackground : Colors.white;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final onPrimaryColor =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header Atas: Tombol Kembali & Judul "Tulis Ulasan"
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
                  Expanded(
                    child: Text(
                      widget.editingReview != null
                          ? 'Edit Ulasan'
                          : 'Tulis Ulasan',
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
              const SizedBox(height: 16),

              // 2. Kartu Form Tulis Ulasan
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
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Pilih buku',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          key: const Key('write_review_book_field'),
                          initialValue: activeBookId,
                          isExpanded: true,
                          dropdownColor: cardColor,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: inputBgColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          items: bookOptions
                              .map(
                                (book) => DropdownMenuItem<String>(
                                  value: book.id,
                                  child: Text(
                                    book.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedBookId = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Judul buku wajib dipilih';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        Text(
                          'Pilih bab ulasan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          key: const Key('write_review_chapter_field'),
                          initialValue: activeChapter,
                          isExpanded: true,
                          dropdownColor: cardColor,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: inputBgColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          items: chapters
                              .map(
                                (chapter) => DropdownMenuItem<String>(
                                  value: chapter,
                                  child: Text(
                                    chapter,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              selectedChapter = value;
                            });
                          },
                        ),
                        const SizedBox(height: 14),

                        Text(
                          'Tulis rangkuman atau ulasan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: const Key('write_review_content_field'),
                          controller: contentController,
                          minLines: 11,
                          maxLines: 18,
                          textAlignVertical: TextAlignVertical.top,
                          style: TextStyle(fontSize: 14, color: textColor),
                          decoration: InputDecoration(
                            hintText:
                                'Catat poin penting bab atau ulasan pribadimu...',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: secondaryTextColor,
                            ),
                            filled: true,
                            fillColor: inputBgColor,
                            contentPadding: const EdgeInsets.all(14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if ((value?.trim() ?? '').isEmpty) {
                              return 'Isi ulasan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        FilledButton.icon(
                          key: const Key('write_review_submit_button'),
                          onPressed:
                              isSubmitting ? null : () => submitReview(bookOptions),
                          style: FilledButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: onPrimaryColor,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          icon: isSubmitting
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: onPrimaryColor,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 18),
                          label: Text(
                            isSubmitting
                                ? 'Menyimpan...'
                                : (widget.editingReview != null
                                    ? 'Simpan Perubahan'
                                    : 'Simpan Ulasan'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

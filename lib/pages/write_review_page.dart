import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../state/catalog_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';

/// Halaman khusus menulis ulasan buku (dibuka dari Detail Buku atau Baca Buku).
class WriteReviewPage extends StatefulWidget {
  const WriteReviewPage({
    super.key,
    this.initialBook,
    this.initialChapter,
  });

  final Book? initialBook;
  final String? initialChapter;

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

  @override
  void initState() {
    super.initState();
    selectedBookId = widget.initialBook?.id;
    selectedChapter = widget.initialChapter ?? chapterOptions[3];
  }

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  // Mengambil daftar pilihan buku dari CatalogState + buku awal jika belum ada.
  List<Book> getBookOptions(List<Book> catalogBooks) {
    final options = List<Book>.of(catalogBooks);
    final initial = widget.initialBook;
    if (initial != null && !options.any((b) => b.id == initial.id)) {
      options.insert(0, initial);
    }
    return options;
  }

  // Mengambil daftar pilihan bab + bab awal jika dikirim dari halaman Baca Buku.
  List<String> getChapterOptions() {
    final options = List<String>.of(chapterOptions);
    final initial = widget.initialChapter;
    if (initial != null && initial.isNotEmpty && !options.contains(initial)) {
      options.insert(0, initial);
    }
    return options;
  }

  // Menyimpan ulasan ke ReviewState lalu kembali ke halaman sebelumnya.
  void submitReview(List<Book> bookOptions) {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (bookOptions.isEmpty) return;

    final chosenBook = bookOptions.firstWhere(
      (b) => b.id == selectedBookId,
      orElse: () => bookOptions.first,
    );

    final rawContent = contentController.text.trim();
    final fullContent = '[$selectedChapter]\n$rawContent';

    context.read<ReviewState>().addReview(
          bookId: chosenBook.id,
          bookTitle: chosenBook.title,
          content: fullContent,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ulasan berhasil disimpan.')),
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
                      'Tulis Ulasan',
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
                          onPressed: () => submitReview(bookOptions),
                          style: FilledButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: onPrimaryColor,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text(
                            'Simpan Ulasan',
                            style: TextStyle(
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

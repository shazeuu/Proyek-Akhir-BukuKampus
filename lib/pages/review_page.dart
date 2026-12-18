import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../state/review_state.dart';

/// Tab 3 (atau dibuka dari Detail Buku): Halaman catatan dan pengiriman ulasan pribadi.
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, this.initialBook});

  final Book? initialBook;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  final _contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.initialBook?.title ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    final bookId = widget.initialBook?.id ??
        title.toLowerCase().replaceAll(RegExp(r'\s+'), '_');

    context.read<ReviewState>().addReview(
          bookId: bookId,
          bookTitle: title,
          content: _contentController.text,
        );

    _contentController.clear();
    if (widget.initialBook == null) {
      _titleController.clear();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ulasan pribadi berhasil ditambahkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ulasan Pribadi'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              label: const Text('POST / GET'),
              labelStyle: textTheme.labelSmall,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: Consumer<ReviewState>(
        builder: (context, state, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const Key('review_title_field'),
                          controller: _titleController,
                          readOnly: widget.initialBook != null,
                          decoration: const InputDecoration(
                            labelText: 'Judul Buku Referensi',
                            hintText: 'mis. Flutter Apprentice',
                          ),
                          validator: (value) {
                            if ((value?.trim() ?? '').isEmpty) {
                              return 'Judul buku wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('review_content_field'),
                          controller: _contentController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Catatan atau Ulasan Pribadi',
                            hintText: 'Tulis rangkuman atau pendapat Anda...',
                          ),
                          validator: (value) {
                            if ((value?.trim() ?? '').isEmpty) {
                              return 'Isi ulasan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          key: const Key('review_submit_button'),
                          onPressed: _submit,
                          child: const Text('Kirim Ulasan'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Daftar Ulasan Pribadi (${state.totalCount})',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (state.reviews.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Belum ada ulasan tersimpan.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ...state.reviews.map(
                  (review) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        title: Text(
                          review.bookTitle,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('"${review.content}"'),
                        ),
                        trailing: IconButton(
                          tooltip: 'Hapus ulasan',
                          onPressed: () => state.deleteReview(review.id),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

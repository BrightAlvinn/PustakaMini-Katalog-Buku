import 'package:flutter/material.dart';

/// Custom reusable widget untuk menampilkan sampul buku (Job 4 & Job 6).
///
/// Memakai `Image.network` apabila URL sampul tersedia, dan otomatis jatuh
/// ke aset lokal `Image.asset('assets/images/book_placeholder.png')` saat kosong/gagal.
class BookCoverImage extends StatelessWidget {
  final String? coverUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final String? heroTag;

  const BookCoverImage({
    super.key,
    required this.coverUrl,
    this.width,
    this.height,
    this.borderRadius = 10,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Image.asset(
      'assets/images/book_placeholder.png',
      width: width,
      height: height,
      fit: BoxFit.cover,
    );

    final url = coverUrl?.trim();
    Widget imageWidget;

    if (url != null && url.isNotEmpty) {
      imageWidget = Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    } else {
      imageWidget = placeholder;
    }

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: imageWidget,
    );

    if (heroTag != null) {
      return Hero(tag: heroTag!, child: clipped);
    }
    return clipped;
  }
}

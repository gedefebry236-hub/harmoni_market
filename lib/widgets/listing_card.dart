import 'package:flutter/material.dart';

import '../models/listing_model.dart';

class ListingCard extends StatelessWidget {
  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _placeholderBg = Color(0xFFEAECEF);

  final ListingModel listing;
  final VoidCallback? onTap;

  const ListingCard({
    super.key,
    required this.listing,
    this.onTap,
  });

  static String formatRupiah(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    final prefix = amount < 0 ? '-Rp ' : 'Rp ';
    return '$prefix$buffer';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _ListingThumbnail(
                imageUrl: listing.imageUrls.isNotEmpty
                    ? listing.imageUrls.first
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatRupiah(listing.price),
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _primaryTeal,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Kondisi: ${listing.condition.isEmpty ? '-' : listing.condition}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'COD: ${listing.codLocationName.isEmpty ? '-' : listing.codLocationName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _textSecondary,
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
  }
}

class _ListingThumbnail extends StatelessWidget {
  final String? imageUrl;

  const _ListingThumbnail({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final hasValidUrl = imageUrl != null &&
        (imageUrl!.startsWith('http://') || imageUrl!.startsWith('https://'));

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 92,
        height: 92,
        color: ListingCard._placeholderBg,
        alignment: Alignment.center,
        child: hasValidUrl
            ? Image.network(
                imageUrl!,
                width: 92,
                height: 92,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) {
                    return child;
                  }
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ListingCard._primaryTeal,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => _placeholder(),
              )
            : _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return const Text(
      'Foto',
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: ListingCard._textSecondary,
      ),
    );
  }
}

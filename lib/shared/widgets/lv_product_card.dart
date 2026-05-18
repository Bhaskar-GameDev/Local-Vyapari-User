import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/image/cloudinary_image.dart';
import '../models/product_card.dart';
import 'lv_distance_chip.dart';
import 'lv_favorite_button.dart';
import 'lv_realtime_badge.dart';

class LvProductCard extends StatelessWidget {
  const LvProductCard({
    required this.product,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    super.key,
  });

  final ProductCard product;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs ', decimalDigits: 0);

    return SizedBox(
      width: 220,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.08,
                    child: CachedNetworkImage(
                      imageUrl: CloudinaryImage.build(
                        product.thumbUrl,
                        CloudinaryImagePreset.productThumb,
                      ),
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const ColoredBox(
                        color: Color(0xFFF0EEE8),
                        child: Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: LvFavoriteButton(
                      isFavorite: isFavorite,
                      onTap: onFavoriteTap ?? () {},
                    ),
                  ),
                  if (product.badge != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: LvRealtimeBadge(
                        label: product.badge!,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  if (product.distanceKm != null)
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: LvDistanceChip(distanceKm: product.distanceKm!),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  product.shopName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.75),
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatter.format(product.hasOffer ? product.offerPrice : product.actualPrice),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (product.hasOffer)
                            Text(
                              formatter.format(product.actualPrice),
                              style: theme.textTheme.bodySmall?.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    LvRealtimeBadge(
                      label: product.isInStock ? 'Live' : 'Out',
                      color: product.isInStock ? const Color(0xFF1D9A6C) : Colors.redAccent,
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

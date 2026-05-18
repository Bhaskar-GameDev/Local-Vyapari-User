import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/image/cloudinary_image.dart';
import '../models/shop_card.dart';
import 'lv_distance_chip.dart';
import 'lv_favorite_button.dart';
import 'lv_realtime_badge.dart';

class LvShopCard extends StatelessWidget {
  const LvShopCard({
    required this.shop,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    super.key,
  });

  final ShopCard shop;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 250,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: CachedNetworkImage(
                        imageUrl: CloudinaryImage.build(
                          shop.logoUrl,
                          CloudinaryImagePreset.shopLogo,
                        ),
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const ColoredBox(
                          color: Color(0xFFF0EEE8),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: Icon(Icons.store_mall_directory_outlined),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shop.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            shop.address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    LvFavoriteButton(
                      isFavorite: isFavorite,
                      onTap: onFavoriteTap ?? () {},
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    LvRealtimeBadge(
                      label: shop.isOpen ? 'Open' : 'Closed',
                      color: shop.isOpen ? const Color(0xFF1D9A6C) : Colors.redAccent,
                    ),
                    if (shop.distanceKm != null) ...[
                      const SizedBox(width: 8),
                      LvDistanceChip(distanceKm: shop.distanceKm!),
                    ],
                    const Spacer(),
                    if (shop.rating != null)
                      Text(
                        '${shop.rating!.toStringAsFixed(1)} ★',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


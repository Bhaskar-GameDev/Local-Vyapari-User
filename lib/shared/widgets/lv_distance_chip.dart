import 'package:flutter/material.dart';

class LvDistanceChip extends StatelessWidget {
  const LvDistanceChip({
    required this.distanceKm,
    super.key,
  });

  final double distanceKm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${distanceKm.toStringAsFixed(1)} km',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

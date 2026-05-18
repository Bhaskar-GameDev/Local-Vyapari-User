import 'package:flutter/material.dart';

class LvShimmerTile extends StatefulWidget {
  const LvShimmerTile({
    this.height = 140,
    this.width = double.infinity,
    super.key,
  });

  final double height;
  final double width;

  @override
  State<LvShimmerTile> createState() => _LvShimmerTileState();
}

class _LvShimmerTileState extends State<LvShimmerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 0.9).animate(_controller),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}

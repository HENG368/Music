import 'package:flutter/material.dart';

class ArtworkTile extends StatelessWidget {
  const ArtworkTile({
    super.key,
    required this.color,
    this.size = 44,
    this.borderRadius = 10,
    this.iconSize = 20,
    this.isPlaying = false,
    this.icon = Icons.music_note_rounded,
  });

  final Color color;
  final double size;
  final double borderRadius;
  final double iconSize;
  final bool isPlaying;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: Icon(
        isPlaying ? Icons.graphic_eq_rounded : icon,
        color: Colors.white.withValues(alpha: 0.92),
        size: iconSize,
      ),
    );
  }
}

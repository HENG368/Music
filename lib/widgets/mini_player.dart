import 'package:flutter/material.dart';

import '../screen/player_screen.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import 'artwork_tile.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, this.margin = const EdgeInsets.fromLTRB(12, 6, 12, 10)});

  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final song = controller.currentSong;
    if (song == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: margin,
      child: Material(
        color: colors.miniPlayer,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PlayerScreen(),
              ),
            );
          },
          child: Container(
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border.withValues(alpha: 0.7)),
            ),
            child: Row(
              children: [
                ArtworkTile(
                  color: song.artColor,
                  size: 42,
                  borderRadius: 9,
                  iconSize: 19,
                  isPlaying: controller.isPlaying,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: controller.playPrevious,
                  icon: Icon(
                    Icons.skip_previous_rounded,
                    color: colors.accent,
                    size: 22,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Previous',
                ),
                IconButton(
                  onPressed: controller.togglePlayback,
                  icon: Icon(
                    controller.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: colors.accent,
                    size: 24,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: controller.isPlaying ? 'Pause' : 'Play',
                ),
                IconButton(
                  onPressed: controller.playNext,
                  icon: Icon(
                    Icons.skip_next_rounded,
                    color: colors.accent,
                    size: 22,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Next',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

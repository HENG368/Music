import 'package:flutter/material.dart';

import '../model/song.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import 'add_to_playlist_sheet.dart';
import 'artwork_tile.dart';

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    this.onTap,
    this.extraMenuLabel,
    this.onExtraMenuSelected,
  });

  final Song song;
  final VoidCallback? onTap;
  final String? extraMenuLabel;
  final VoidCallback? onExtraMenuSelected;

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final isCurrent = controller.currentSong?.id == song.id;
    final isLiked = controller.isLiked(song.id);

    return InkWell(
      onTap: onTap ?? () => controller.playSong(song),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            ArtworkTile(
              color: song.artColor,
              size: 46,
              borderRadius: 11,
              iconSize: 21,
              isPlaying: isCurrent && controller.isPlaying,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isCurrent ? colors.accent : colors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.textMuted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => controller.toggleLike(song.id),
              icon: Icon(
                isLiked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 19,
                color: isLiked ? colors.liked : colors.textSecondary,
              ),
              tooltip: isLiked ? 'Unlike song' : 'Like song',
              visualDensity: VisualDensity.compact,
            ),
            PopupMenuButton<String>(
              color: colors.surfaceElevated,
              icon: Icon(
                Icons.more_horiz_rounded,
                size: 20,
                color: colors.textMuted,
              ),
              onSelected: (value) {
                switch (value) {
                  case 'queue':
                    controller.addToQueue(song);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added "${song.title}" to Up Next'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    break;
                  case 'playlist':
                    showAddToPlaylistSheet(context, song);
                    break;
                  case 'extra':
                    onExtraMenuSelected?.call();
                    break;
                  case 'remove':
                    controller.removeSong(song);
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'queue',
                  child: Text('Add to queue'),
                ),
                const PopupMenuItem(
                  value: 'playlist',
                  child: Text('Add to playlist'),
                ),
                if (extraMenuLabel != null)
                  PopupMenuItem(
                    value: 'extra',
                    child: Text(extraMenuLabel!),
                  ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove from library'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

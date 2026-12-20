import 'package:flutter/material.dart';

import '../model/song.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import 'artwork_tile.dart';
import 'text_prompt_dialog.dart';

Future<void> showAddToPlaylistSheet(BuildContext context, Song song) {
  final colors = context.appColors;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return _AddToPlaylistSheetBody(song: song);
    },
  );
}

class _AddToPlaylistSheetBody extends StatelessWidget {
  const _AddToPlaylistSheetBody({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final playlists = controller.playlists;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Add to playlist',
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${song.title} · ${song.artist}',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const ArtworkTile(
                color: Color(0xFF7C54A8),
                size: 42,
                icon: Icons.favorite_rounded,
              ),
              title: Text(
                'Liked Songs',
                style: TextStyle(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${controller.likedCount} songs',
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
              trailing: Icon(
                controller.isLiked(song.id)
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                color: colors.accent,
              ),
              onTap: () {
                controller.toggleLike(song.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      controller.isLiked(song.id)
                          ? 'Added "${song.title}" to Liked Songs'
                          : 'Removed "${song.title}" from Liked Songs',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ...playlists.map((playlist) {
              final alreadyAdded = playlist.songIds.contains(song.id);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ArtworkTile(color: playlist.artColor, size: 42),
                title: Text(
                  playlist.name,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${playlist.songIds.length} songs',
                  style: TextStyle(color: colors.textMuted, fontSize: 12),
                ),
                trailing: Icon(
                  alreadyAdded
                      ? Icons.check_circle_rounded
                      : Icons.add_circle_outline_rounded,
                  color: alreadyAdded ? colors.accent : colors.textMuted,
                ),
                onTap: () {
                  if (alreadyAdded) {
                    controller.removeSongFromPlaylist(playlist.id, song.id);
                  } else {
                    controller.addSongToPlaylist(playlist.id, song.id);
                  }
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        alreadyAdded
                            ? 'Removed "${song.title}" from ${playlist.name}'
                            : 'Added "${song.title}" to ${playlist.name}',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              );
            }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.surfaceElevated,
                  foregroundColor: colors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final createdName = await showTextPromptDialog(
                    context: context,
                    title: 'New Playlist',
                    confirmLabel: 'Create',
                    hintText: 'Playlist name',
                  );
                  if (createdName != null && createdName.trim().isNotEmpty) {
                    controller.createPlaylist(
                      createdName,
                      initialSongIds: [song.id],
                    );
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  }
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New Playlist'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../model/playlist.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/artwork_tile.dart';
import '../widgets/text_prompt_dialog.dart';
import 'playlist_detail_screen.dart';
import 'search_screen.dart';

class PlaylistScreen extends StatelessWidget {
  const PlaylistScreen({super.key});

  Future<void> _showCreatePlaylistDialog(BuildContext context) async {
    final controller = MusicScope.of(context);
    final createdName = await showTextPromptDialog(
      context: context,
      title: 'Create playlist',
      confirmLabel: 'Create',
      hintText: 'e.g. Late Night Drive',
    );
    if (createdName != null && createdName.trim().isNotEmpty) {
      controller.createPlaylist(createdName);
    }
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    Playlist playlist,
  ) async {
    final controller = MusicScope.of(context);
    final updated = await showTextPromptDialog(
      context: context,
      title: 'Rename playlist',
      confirmLabel: 'Save',
      initialValue: playlist.name,
    );
    if (updated != null && updated.trim().isNotEmpty) {
      controller.renamePlaylist(playlist.id, updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final likedCount = controller.likedCount;
    final playlists = controller.playlists;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 14),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Playlists',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Your collections',
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Search songs',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SearchScreen(),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.search_rounded,
                      color: colors.textSecondary,
                      size: 22,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Create playlist',
                    onPressed: () => _showCreatePlaylistDialog(context),
                    icon: Icon(
                      Icons.add_rounded,
                      color: colors.textPrimary,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _PlaylistCard(
                  color: const Color(0xFF7C54A8),
                  title: '♥ Liked Songs',
                  subtitle: 'System playlist · $likedCount songs',
                  isSystem: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const PlaylistDetailScreen(playlistId: 'liked'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                ...playlists.map((playlist) {
                  final count = controller.songsForPlaylist(playlist).length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PlaylistCard(
                      color: playlist.artColor,
                      title: playlist.name,
                      subtitle: '$count song${count == 1 ? '' : 's'}',
                      isSystem: false,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                PlaylistDetailScreen(playlistId: playlist.id),
                          ),
                        );
                      },
                      onRename: () => _showRenameDialog(context, playlist),
                      onDelete: () => controller.deletePlaylist(playlist.id),
                    ),
                  );
                }),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.isSystem,
    required this.onTap,
    this.onRename,
    this.onDelete,
  });

  final Color color;
  final String title;
  final String subtitle;
  final bool isSystem;
  final VoidCallback onTap;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              ArtworkTile(
                color: color,
                size: 50,
                borderRadius: 11,
                iconSize: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSystem)
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.textMuted,
                  size: 20,
                )
              else
                PopupMenuButton<String>(
                  color: colors.surfaceElevated,
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: colors.textMuted,
                    size: 20,
                  ),
                  onSelected: (value) {
                    if (value == 'rename') {
                      onRename?.call();
                    } else if (value == 'delete') {
                      onDelete?.call();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

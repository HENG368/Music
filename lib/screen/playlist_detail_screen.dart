import 'package:flutter/material.dart';

import '../features/playlist_functions.dart';
import '../model/playlist.dart';
import '../model/song.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/artwork_tile.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import '../widgets/text_prompt_dialog.dart';

class PlaylistDetailScreen extends StatefulWidget {
  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
    this.fallbackPlaylist,
  });

  final String playlistId;
  final Playlist? fallbackPlaylist;

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  bool _searching = false;
  final TextEditingController _filterController = TextEditingController();
  String _filterQuery = '';

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  Future<void> _renamePlaylist(BuildContext context, Playlist playlist) async {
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

  Future<void> _showAddSongsSheet(
    BuildContext context,
    Playlist playlist,
  ) async {
    final controller = MusicScope.of(context);
    final colors = context.appColors;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (sheetContext, scrollController) {
            final current =
                controller.playlistById(playlist.id) ?? playlist;
            final currentIds = current.songIds.toSet();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Column(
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
                    'Add songs to ${current.name}',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: controller.songs.isEmpty
                        ? Center(
                            child: Text(
                              'No songs available. Import local audio files from your Library first.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 13.5,
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: controller.songs.length,
                            itemBuilder: (context, index) {
                              final song = controller.songs[index];
                              final inPlaylist = current.id == 'liked'
                                  ? controller.isLiked(song.id)
                                  : currentIds.contains(song.id);
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: ArtworkTile(
                                  color: song.artColor,
                                  size: 42,
                                  borderRadius: 10,
                                ),
                                title: Text(
                                  song.title,
                                  style: TextStyle(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  song.artist,
                                  style: TextStyle(
                                    color: colors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: Icon(
                                  inPlaylist
                                      ? Icons.check_circle_rounded
                                      : Icons.add_circle_outline_rounded,
                                  color:
                                      inPlaylist ? colors.accent : colors.textMuted,
                                ),
                                onTap: () {
                                  if (inPlaylist) {
                                    controller.removeSongFromPlaylist(
                                      current.id,
                                      song.id,
                                    );
                                  } else {
                                    controller.addSongToPlaylist(
                                      current.id,
                                      song.id,
                                    );
                                  }
                                  setState(() {});
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final playlist =
        controller.playlistById(widget.playlistId) ?? widget.fallbackPlaylist;

    if (playlist == null) {
      return const Scaffold(
        body: Center(child: Text('Playlist not found')),
      );
    }

    final isEditablePlaylist =
        controller.playlistById(widget.playlistId) != null;
    final allSongs = controller.songsForPlaylist(playlist);
    final filteredSongs = filterPlaylistSongs(allSongs, _filterQuery);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.chevron_left_rounded,
                      color: colors.textPrimary,
                      size: 28,
                    ),
                    tooltip: 'Back',
                  ),
                  Expanded(
                    child: Text(
                      playlist.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Search in playlist',
                    onPressed: () {
                      setState(() {
                        _searching = !_searching;
                        if (!_searching) {
                          _filterController.clear();
                          _filterQuery = '';
                        }
                      });
                    },
                    icon: Icon(
                      Icons.search_rounded,
                      color: _searching ? colors.accent : colors.textSecondary,
                      size: 21,
                    ),
                  ),
                  if (isEditablePlaylist && !playlist.isSystem)
                    IconButton(
                      tooltip: 'Rename playlist',
                      onPressed: () => _renamePlaylist(context, playlist),
                      icon: Icon(
                        Icons.edit_outlined,
                        color: colors.textSecondary,
                        size: 20,
                      ),
                    ),
                  PopupMenuButton<String>(
                    color: colors.surfaceElevated,
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      color: colors.textSecondary,
                      size: 21,
                    ),
                    onSelected: (value) {
                      if (value == 'queue_all') {
                        for (final song in allSongs) {
                          controller.addToQueue(song);
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Queued ${allSongs.length} tracks'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } else if (value == 'delete' &&
                          isEditablePlaylist &&
                          !playlist.isSystem) {
                        controller.deletePlaylist(playlist.id);
                        Navigator.of(context).pop();
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'queue_all',
                        child: Text('Add all to queue'),
                      ),
                      if (isEditablePlaylist && !playlist.isSystem)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete playlist'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (_searching)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
                child: TextField(
                  controller: _filterController,
                  autofocus: true,
                  onChanged: (value) => setState(() => _filterQuery = value),
                  style: TextStyle(color: colors.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Filter songs in ${playlist.name}...',
                    hintStyle: TextStyle(color: colors.textMuted, fontSize: 13),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: colors.textMuted,
                    ),
                    filled: true,
                    fillColor: colors.surfaceInput,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 26,
                              horizontal: 18,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: colors.border.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Column(
                              children: [
                                ArtworkTile(
                                  color: playlist.artColor,
                                  size: 104,
                                  borderRadius: 16,
                                  iconSize: 34,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  playlist.name.toUpperCase(),
                                  style: TextStyle(
                                    color: colors.accent,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${allSongs.length} song${allSongs.length == 1 ? '' : 's'} · ${playlist.genreTag ?? 'Offline playlist'}',
                                  style: TextStyle(
                                    color: colors.textMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 44,
                                  child: FilledButton.icon(
                                    onPressed: allSongs.isEmpty
                                        ? null
                                        : () =>
                                            controller.playPlaylist(allSongs),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: colors.accent,
                                      foregroundColor: const Color(0xFF0D0B14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 20,
                                    ),
                                    label: const Text(
                                      'Play All',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (isEditablePlaylist) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: SizedBox(
                                    height: 44,
                                    child: FilledButton.icon(
                                      onPressed: () =>
                                          _showAddSongsSheet(context, playlist),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: colors.surfaceElevated,
                                        foregroundColor: colors.textPrimary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: 19,
                                      ),
                                      label: const Text(
                                        'Add Songs',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (filteredSongs.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 24,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Center(
                          child: Text(
                            allSongs.isEmpty
                                ? 'No songs yet. Tap + Add Songs to build this playlist.'
                                : 'No matching songs in this playlist.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.textMuted,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                      sliver: SliverList.builder(
                        itemCount: filteredSongs.length,
                        itemBuilder: (context, index) {
                          final Song song = filteredSongs[index];
                          return SongTile(
                            song: song,
                            onTap: () => controller.playSong(
                              song,
                              queueContext: filteredSongs,
                            ),
                            extraMenuLabel: isEditablePlaylist
                                ? 'Remove from playlist'
                                : null,
                            onExtraMenuSelected: isEditablePlaylist
                                ? () => controller.removeSongFromPlaylist(
                                    playlist.id,
                                    song.id,
                                  )
                                : null,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: MiniPlayer(margin: EdgeInsets.fromLTRB(12, 6, 12, 12)),
      ),
    );
  }
}

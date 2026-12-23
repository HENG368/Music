import 'package:flutter/material.dart';

import '../features/format_functions.dart';
import '../model/playlist.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/artwork_tile.dart';
import '../widgets/song_tile.dart';
import 'playlist_detail_screen.dart';
import 'search_screen.dart';
import 'setting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenLibrary});

  final VoidCallback? onOpenLibrary;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showAllRecent = false;

  Future<void> _importMusic(BuildContext context) async {
    final controller = MusicScope.of(context);
    final added = await controller.importLocalSongs();
    if (!context.mounted) {
      return;
    }
    if (added > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Imported $added audio track${added == 1 ? '' : 's'}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (controller.statusMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.statusMessage!),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openMix(BuildContext context, RecommendedMix mix) {
    final syntheticPlaylist = Playlist(
      id: mix.id,
      name: mix.title,
      artColor: mix.artColor,
      songIds: mix.songIds,
      genreTag: mix.genre,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlaylistDetailScreen(
          playlistId: mix.id,
          fallbackPlaylist: syntheticPlaylist,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final recent = controller.recentlyPlayedSongs;
    final displayedRecent =
        _showAllRecent ? recent : recent.take(2).toList(growable: false);
    final listenerName = controller.settings.listenerName;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Music App',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (listenerName.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              formatPersonalizedGreeting(listenerName),
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12.5,
                              ),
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
                      size: 23,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SettingScreen(),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.settings_outlined,
                      color: colors.textSecondary,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (controller.songs.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 48,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colors.border.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.library_music_outlined,
                        size: 40,
                        color: colors.textMuted,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No songs available',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Import local audio files from your device to start listening.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => _importMusic(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.accent,
                          foregroundColor: const Color(0xFF0D0B14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 19),
                        label: const Text(
                          'Import Music',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            if (controller.recommendedMixes.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Recommended for you',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 218,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: controller.recommendedMixes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final mix = controller.recommendedMixes[index];
                      return _RecommendedMixCard(
                        mix: mix,
                        onTap: () => _openMix(context, mix),
                      );
                    },
                  ),
                ),
              ),
            ],
            if (recent.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Text(
                        'Recently played',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (recent.length > 2)
                        GestureDetector(
                          onTap: () {
                            setState(() => _showAllRecent = !_showAllRecent);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              _showAllRecent ? 'Show less' : 'See all',
                              style: TextStyle(
                                color: colors.accent,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                sliver: SliverList.builder(
                  itemCount: displayedRecent.length,
                  itemBuilder: (context, index) {
                    final song = displayedRecent[index];
                    return SongTile(
                      song: song,
                      onTap: () => controller.playSong(
                        song,
                        queueContext: recent,
                      ),
                    );
                  },
                ),
              ),
            ] else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Text(
                        'Your songs',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (widget.onOpenLibrary != null)
                        GestureDetector(
                          onTap: widget.onOpenLibrary,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              'See all',
                              style: TextStyle(
                                color: colors.accent,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                sliver: SliverList.builder(
                  itemCount: controller.songs.length.clamp(0, 5),
                  itemBuilder: (context, index) {
                    final song = controller.songs[index];
                    return SongTile(
                      song: song,
                      onTap: () => controller.playSong(
                        song,
                        queueContext: controller.songs,
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RecommendedMixCard extends StatelessWidget {
  const _RecommendedMixCard({required this.mix, required this.onTap});

  final RecommendedMix mix;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 158,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border.withValues(alpha: 0.65)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ArtworkTile(
              color: mix.artColor,
              size: 136,
              borderRadius: 12,
              iconSize: 32,
            ),
            const SizedBox(height: 10),
            Text(
              mix.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              mix.songCountLabel,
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
    );
  }
}

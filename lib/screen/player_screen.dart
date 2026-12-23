import 'package:flutter/material.dart';

import '../features/format_functions.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/add_to_playlist_sheet.dart';
import '../widgets/artwork_tile.dart';
import 'queue_screen.dart';
import 'setting_screen.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final song = controller.currentSong;

    if (song == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            controller.songs.isEmpty
                ? 'No songs available'
                : 'No track selected',
            style: TextStyle(color: colors.textMuted),
          ),
        ),
      );
    }

    final isLiked = controller.isLiked(song.id);
    final totalMs = controller.duration.inMilliseconds.toDouble();
    final positionMs = totalMs <= 0
        ? 0.0
        : controller.position.inMilliseconds
            .clamp(0, controller.duration.inMilliseconds)
            .toDouble();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
          child: Column(
            children: [
              Row(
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
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SettingScreen(),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.tune_rounded,
                      color: colors.textSecondary,
                      size: 20,
                    ),
                    tooltip: 'Settings',
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: ArtworkTile(
                        color: song.artColor,
                        size: 300,
                        borderRadius: 20,
                        iconSize: 44,
                        isPlaying: controller.isPlaying,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 14,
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
                      color: isLiked ? colors.liked : colors.textSecondary,
                      size: 24,
                    ),
                    tooltip: isLiked ? 'Unlike' : 'Like',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SliderTheme(
                data: Theme.of(context).sliderTheme.copyWith(
                      trackHeight: 3.5,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 5,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                    ),
                child: Slider(
                  value: positionMs,
                  max: totalMs <= 0 ? 1 : totalMs,
                  onChanged: totalMs <= 0
                      ? null
                      : (value) => controller.seek(
                            Duration(milliseconds: value.round()),
                          ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatDuration(controller.position),
                      style: TextStyle(color: colors.textMuted, fontSize: 11.5),
                    ),
                    Text(
                      formatDuration(controller.duration),
                      style: TextStyle(color: colors.textMuted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: controller.toggleShuffle,
                    icon: Icon(
                      Icons.shuffle_rounded,
                      size: 22,
                      color: controller.isShuffle
                          ? colors.accent
                          : colors.textMuted,
                    ),
                    tooltip: 'Shuffle',
                  ),
                  IconButton(
                    onPressed: controller.playPrevious,
                    icon: Icon(
                      Icons.skip_previous_rounded,
                      size: 32,
                      color: colors.textPrimary,
                    ),
                    tooltip: 'Previous track',
                  ),
                  SizedBox(
                    width: 62,
                    height: 62,
                    child: Material(
                      color: colors.accent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: controller.togglePlayback,
                        child: Icon(
                          controller.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: const Color(0xFF0D0B14),
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: controller.playNext,
                    icon: Icon(
                      Icons.skip_next_rounded,
                      size: 32,
                      color: colors.textPrimary,
                    ),
                    tooltip: 'Next track',
                  ),
                  IconButton(
                    onPressed: controller.cycleRepeatMode,
                    icon: Icon(
                      controller.repeatMode == TrackRepeatMode.one
                          ? Icons.repeat_one_rounded
                          : Icons.repeat_rounded,
                      size: 22,
                      color: controller.repeatMode == TrackRepeatMode.off
                          ? colors.textMuted
                          : colors.accent,
                    ),
                    tooltip: 'Repeat mode',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton.icon(
                  onPressed: () => showAddToPlaylistSheet(context, song),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.surfaceElevated,
                    foregroundColor: colors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text(
                    'Add to Playlist',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      showEqualizerSheet(context);
                    },
                    icon: Icon(
                      Icons.equalizer_rounded,
                      color: colors.accent,
                      size: 22,
                    ),
                    tooltip: 'Equalizer',
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const QueueScreen(),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.queue_music_rounded,
                      color: colors.textSecondary,
                      size: 22,
                    ),
                    tooltip: 'Open queue',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.volume_down_rounded,
                    color: colors.textMuted,
                    size: 19,
                  ),
                  Expanded(
                    child: Slider(
                      value: controller.volume,
                      onChanged: controller.setVolume,
                    ),
                  ),
                  Icon(
                    Icons.volume_up_rounded,
                    color: colors.textMuted,
                    size: 19,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

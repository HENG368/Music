import 'package:flutter/material.dart';

import '../../features/format_functions.dart';
import '../../service/music_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/artwork_tile.dart';

class WelcomeGreetingSubPage extends StatelessWidget {
  const WelcomeGreetingSubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _GreetingSlideLayout(
      badgeText: '${timeOfDayGreeting()} · Offline Player',
      badgeIcon: Icons.waving_hand_rounded,
      visual: _HeroLogoVisual(colors: colors),
      title: 'Welcome to Music App',
      subtitle:
          'Your personal offline audio sanctuary. Enjoy your songs anywhere with zero distractions and smooth playback.',
    );
  }
}

class LibraryGreetingSubPage extends StatelessWidget {
  const LibraryGreetingSubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _GreetingSlideLayout(
      badgeText: 'Smart Library & Search',
      badgeIcon: Icons.library_music_rounded,
      visual: _LibraryPreviewCard(colors: colors),
      title: 'Organize & Find Instantly',
      subtitle:
          'Filter tracks by genre, import local audio from your device, and search any song title or artist in milliseconds.',
    );
  }
}

class PlaylistsQueueGreetingSubPage extends StatelessWidget {
  const PlaylistsQueueGreetingSubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _GreetingSlideLayout(
      badgeText: 'Curated Collections',
      badgeIcon: Icons.queue_music_rounded,
      visual: _PlaylistsPreviewCard(colors: colors),
      title: 'Playlists & Live Queue',
      subtitle:
          'Build Study Focus or Morning Run playlists, heart your favorites, and drag to reorder what plays up next.',
    );
  }
}

class PersonalizeGreetingSubPage extends StatelessWidget {
  const PersonalizeGreetingSubPage({
    super.key,
    required this.nameController,
  });

  final TextEditingController nameController;

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final currentTheme = controller.settings.themeOption;

    return _GreetingSlideLayout(
      badgeText: 'Make It Yours',
      badgeIcon: Icons.auto_awesome_rounded,
      visual: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'YOUR NAME (OPTIONAL)',
              style: TextStyle(
                color: colors.accent,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              onChanged: controller.setListenerName,
              style: TextStyle(color: colors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'What should we call you?',
                hintStyle: TextStyle(color: colors.textMuted, fontSize: 14),
                prefixIcon: Icon(
                  Icons.person_outline_rounded,
                  color: colors.accent,
                  size: 20,
                ),
                filled: true,
                fillColor: colors.surfaceInput,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'CHOOSE YOUR THEME',
              style: TextStyle(
                color: colors.accent,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: AppThemeOption.values.map((option) {
                final selected = currentTheme == option;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: option == AppThemeOption.values.last ? 0 : 8,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => controller.updateSettings(
                        controller.settings.copyWith(themeOption: option),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.accent
                              : colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? colors.accent : colors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          option.label,
                          style: TextStyle(
                            color: selected
                                ? const Color(0xFF0D0B14)
                                : colors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      title: 'Tuned to Your Vibe',
      subtitle:
          'Personalize your greeting and listening theme now — or jump right into your music library.',
    );
  }
}

class _GreetingSlideLayout extends StatelessWidget {
  const _GreetingSlideLayout({
    required this.badgeText,
    required this.badgeIcon,
    required this.visual,
    required this.title,
    required this.subtitle,
  });

  final String badgeText;
  final IconData badgeIcon;
  final Widget visual;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: colors.accentSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(badgeIcon, size: 15, color: colors.accent),
                const SizedBox(width: 7),
                Text(
                  badgeText,
                  style: TextStyle(
                    color: colors.accent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          visual,
          const SizedBox(height: 30),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroLogoVisual extends StatelessWidget {
  const _HeroLogoVisual({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      height: 210,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            colors.accentStrong.withValues(alpha: 0.32),
            colors.accent.withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 142,
        height: 142,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(36),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4A257A), Color(0xFF9B5CFF)],
          ),
          boxShadow: [
            BoxShadow(
              color: colors.accentStrong.withValues(alpha: 0.38),
              blurRadius: 34,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Image.asset(
          'assets/logomusic-removebg.png',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.music_note_rounded,
            size: 64,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _LibraryPreviewCard extends StatelessWidget {
  const _LibraryPreviewCard({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surfaceInput,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 17, color: colors.textMuted),
                const SizedBox(width: 8),
                Text(
                  'Search title or artist...',
                  style: TextStyle(color: colors.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: ['All', 'Pop', 'Rock', 'Chill'].map((chip) {
              final active = chip == 'All';
              return Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: active ? colors.accent : colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  chip,
                  style: TextStyle(
                    color: active ? const Color(0xFF0D0B14) : colors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          _PreviewTrackRow(
            color: const Color(0xFF7C54A8),
            title: 'Midnight City',
            artist: 'M83',
            liked: true,
            colors: colors,
          ),
          const SizedBox(height: 10),
          _PreviewTrackRow(
            color: const Color(0xFFC07A56),
            title: 'Sunset Lover',
            artist: 'Petit Biscuit',
            liked: false,
            colors: colors,
          ),
        ],
      ),
    );
  }
}

class _PlaylistsPreviewCard extends StatelessWidget {
  const _PlaylistsPreviewCard({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          _PreviewPlaylistRow(
            color: const Color(0xFF7C54A8),
            title: '♥ Liked Songs',
            subtitle: 'System playlist · 5 songs',
            colors: colors,
          ),
          const SizedBox(height: 10),
          _PreviewPlaylistRow(
            color: const Color(0xFF557594),
            title: 'Study Focus',
            subtitle: '8 songs · Offline playlist',
            colors: colors,
          ),
          const SizedBox(height: 10),
          _PreviewPlaylistRow(
            color: const Color(0xFFA66B4B),
            title: 'Morning Run',
            subtitle: '5 songs · Offline playlist',
            colors: colors,
          ),
        ],
      ),
    );
  }
}

class _PreviewTrackRow extends StatelessWidget {
  const _PreviewTrackRow({
    required this.color,
    required this.title,
    required this.artist,
    required this.liked,
    required this.colors,
  });

  final Color color;
  final String title;
  final String artist;
  final bool liked;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ArtworkTile(color: color, size: 38, borderRadius: 9, iconSize: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                artist,
                style: TextStyle(color: colors.textMuted, fontSize: 11.5),
              ),
            ],
          ),
        ),
        Icon(
          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 17,
          color: liked ? colors.liked : colors.textMuted,
        ),
      ],
    );
  }
}

class _PreviewPlaylistRow extends StatelessWidget {
  const _PreviewPlaylistRow({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.colors,
  });

  final Color color;
  final String title;
  final String subtitle;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ArtworkTile(color: color, size: 40, borderRadius: 9, iconSize: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: colors.textMuted, fontSize: 11.5),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: colors.textMuted),
        ],
      ),
    );
  }
}

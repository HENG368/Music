import 'package:flutter/material.dart';

import '../features/permission_functions.dart';
import '../features/settings_functions.dart';
import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import 'welcome/permission_screen.dart';
import 'welcome/welcome_screen.dart';

Future<void> showEqualizerSheet(BuildContext context) {
  final colors = context.appColors;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _EqualizerSheetBody(),
  );
}

class _EqualizerSheetBody extends StatelessWidget {
  const _EqualizerSheetBody();

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final settings = controller.settings;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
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
              'Equalizer',
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: equalizerPresets.keys.map((presetName) {
                final active = settings.equalizerPreset == presetName;
                return ChoiceChip(
                  label: Text(presetName),
                  selected: active,
                  selectedColor: colors.accent,
                  backgroundColor: colors.surfaceElevated,
                  labelStyle: TextStyle(
                    color: active
                        ? const Color(0xFF0D0B14)
                        : colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) => controller.selectEqualizerPreset(presetName),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            ...List.generate(equalizerFrequencyLabels.length, (index) {
              final value = index < settings.equalizerBands.length
                  ? settings.equalizerBands[index]
                  : 0.0;
              return Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(
                      equalizerFrequencyLabels[index],
                      style: TextStyle(color: colors.textMuted, fontSize: 12),
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      min: -6,
                      max: 6,
                      value: value.clamp(-6, 6),
                      onChanged: (next) =>
                          controller.setEqualizerBand(index, next),
                    ),
                  ),
                  SizedBox(
                    width: 42,
                    child: Text(
                      '${value >= 0 ? '+' : ''}${value.toStringAsFixed(1)}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(String title, String subtitle) {
    return matchesSettingQuery(
      query: _query,
      title: title,
      subtitle: subtitle,
    );
  }

  Future<void> _showThemeSheet(BuildContext context) async {
    final controller = MusicScope.of(context);
    final colors = context.appColors;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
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
                  'Choose Theme',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ...AppThemeOption.values.map((option) {
                  final selected = controller.settings.themeOption == option;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      option.label,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? colors.accent : colors.textMuted,
                    ),
                    onTap: () {
                      controller.updateSettings(
                        controller.settings.copyWith(themeOption: option),
                      );
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showFoldersSheet(BuildContext context) async {
    final controller = MusicScope.of(context);
    final colors = context.appColors;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final folders = controller.settings.indexedFolders;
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
                  'Music folders',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ...folders.map(
                  (folder) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.folder_outlined, color: colors.accent),
                    title: Text(
                      folder,
                      style: TextStyle(color: colors.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      final added = await controller.importLocalSongs();
                      if (context.mounted && added > 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Imported $added local audio files'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: const Color(0xFF0D0B14),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Import audio files'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    final colors = context.appColors;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        title: const Text('About Music'),
        content: const Text(
          'Offline music player · Version 1.0.0\n\n'
          'Built with Flutter for smooth local playback, custom playlists, queue management, and distraction-free listening.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WelcomeScreen(isReplay: true),
                ),
              );
            },
            child: const Text('Replay Welcome'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final settings = controller.settings;

    final showGapless = _matches(
      'Gapless playback',
      'Play tracks without silence',
    );
    final showResume = _matches(
      'Resume playback',
      'Continue where you left off',
    );
    final showCrossfade = _matches(
      'Crossfade',
      'Blend smoothly between tracks',
    );
    final showEq = _matches('Equalizer', 'Customize your sound');
    final showTheme = _matches('Theme', 'Match your listening mood');
    final showFolders = _matches('Music folders', 'folders indexed');
    final showPermission = _matches('Audio permission', 'device audio access');
    final showStorage = _matches('Storage', '1.8 GB used');
    final showAbout = _matches(
      'About Music',
      'Offline music player · Version 1.0.0',
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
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
                const SizedBox(width: 4),
                Text(
                  'Settings',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showSearch = !_showSearch;
                      if (!_showSearch) {
                        _searchController.clear();
                        _query = '';
                      }
                    });
                  },
                  icon: Icon(
                    Icons.search_rounded,
                    color: _showSearch ? colors.accent : colors.textSecondary,
                  ),
                  tooltip: 'Search settings',
                ),
              ],
            ),
            if (_showSearch) ...[
              const SizedBox(height: 6),
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                style: TextStyle(color: colors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search settings...',
                  hintStyle: TextStyle(color: colors.textMuted, fontSize: 13.5),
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
            ],
            if (showGapless || showResume || showCrossfade) ...[
              const SizedBox(height: 14),
              _SectionHeading(label: 'PLAYBACK', colors: colors),
              _SettingsCard(
                colors: colors,
                children: [
                  if (showGapless)
                    _ToggleSettingRow(
                      title: 'Gapless playback',
                      subtitle: 'Play tracks without silence',
                      value: settings.gaplessPlayback,
                      onChanged: (value) => controller.updateSettings(
                        settings.copyWith(gaplessPlayback: value),
                      ),
                    ),
                  if (showResume)
                    _ToggleSettingRow(
                      title: 'Resume playback',
                      subtitle: 'Continue where you left off',
                      value: settings.resumePlayback,
                      onChanged: (value) => controller.updateSettings(
                        settings.copyWith(resumePlayback: value),
                      ),
                    ),
                  if (showCrossfade)
                    _ToggleSettingRow(
                      title: 'Crossfade',
                      subtitle: 'Blend smoothly between tracks',
                      value: settings.crossfade,
                      onChanged: (value) => controller.updateSettings(
                        settings.copyWith(crossfade: value),
                      ),
                    ),
                ],
              ),
            ],
            if (showEq || showTheme) ...[
              const SizedBox(height: 20),
              _SectionHeading(label: 'SOUND & APPEARANCE', colors: colors),
              _SettingsCard(
                colors: colors,
                children: [
                  if (showEq)
                    _NavigationSettingRow(
                      title: 'Equalizer',
                      subtitle: 'Customize your sound',
                      trailingText: settings.equalizerPreset,
                      onTap: () => showEqualizerSheet(context),
                    ),
                  if (showTheme)
                    _NavigationSettingRow(
                      title: 'Theme',
                      subtitle: 'Match your listening mood',
                      trailingText: settings.themeOption.label,
                      onTap: () => _showThemeSheet(context),
                    ),
                ],
              ),
            ],
            if (showFolders || showPermission || showStorage) ...[
              const SizedBox(height: 20),
              _SectionHeading(label: 'LIBRARY', colors: colors),
              _SettingsCard(
                colors: colors,
                children: [
                  if (showFolders)
                    _NavigationSettingRow(
                      title: 'Music folders',
                      subtitle:
                          '${settings.indexedFolders.length} folders indexed',
                      onTap: () => _showFoldersSheet(context),
                    ),
                  if (showPermission)
                    _NavigationSettingRow(
                      title: 'Audio permission',
                      subtitle: 'Manage device audio access',
                      trailingText:
                          permissionStatusLabel(controller.audioAccessStatus),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const PermissionScreen(isFromSettings: true),
                          ),
                        );
                      },
                    ),
                  if (showStorage)
                    _NavigationSettingRow(
                      title: 'Storage',
                      subtitle: '1.8 GB used · 30.2 GB free',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${controller.songs.length} offline tracks indexed (1.8 GB used)',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ],
            if (showAbout) ...[
              const SizedBox(height: 20),
              _SectionHeading(label: 'ABOUT', colors: colors),
              _SettingsCard(
                colors: colors,
                children: [
                  _NavigationSettingRow(
                    title: 'About Music',
                    subtitle: 'Offline music player · Version 1.0.0',
                    onTap: () => _showAboutDialog(context),
                  ),
                  _NavigationSettingRow(
                    title: 'Welcome tour',
                    subtitle: 'View greeting sub-pages again',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const WelcomeScreen(isReplay: true),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.label, required this.colors});

  final String label;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          color: colors.accent,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.colors, required this.children});

  final AppColors colors;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colors.border.withValues(alpha: 0.5),
              ),
          ],
        ],
      ),
    );
  }
}

class _ToggleSettingRow extends StatelessWidget {
  const _ToggleSettingRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: colors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _NavigationSettingRow extends StatelessWidget {
  const _NavigationSettingRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingText,
  });

  final String title;
  final String subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: colors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              Icons.chevron_right_rounded,
              color: colors.textMuted,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }
}

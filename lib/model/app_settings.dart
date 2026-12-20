import '../theme/app_theme.dart';

class AppSettings {
  const AppSettings({
    this.gaplessPlayback = true,
    this.resumePlayback = true,
    this.crossfade = false,
    this.themeOption = AppThemeOption.dark,
    this.equalizerPreset = 'Balanced',
    this.equalizerBands = const [0.0, 1.5, 0.5, 1.0, 2.0],
    this.indexedFolders = const ['/Music/Downloads', '/Music/Offline'],
    this.listenerName = '',
  });

  final bool gaplessPlayback;
  final bool resumePlayback;
  final bool crossfade;
  final AppThemeOption themeOption;
  final String equalizerPreset;
  final List<double> equalizerBands;
  final List<String> indexedFolders;
  final String listenerName;

  AppSettings copyWith({
    bool? gaplessPlayback,
    bool? resumePlayback,
    bool? crossfade,
    AppThemeOption? themeOption,
    String? equalizerPreset,
    List<double>? equalizerBands,
    List<String>? indexedFolders,
    String? listenerName,
  }) {
    return AppSettings(
      gaplessPlayback: gaplessPlayback ?? this.gaplessPlayback,
      resumePlayback: resumePlayback ?? this.resumePlayback,
      crossfade: crossfade ?? this.crossfade,
      themeOption: themeOption ?? this.themeOption,
      equalizerPreset: equalizerPreset ?? this.equalizerPreset,
      equalizerBands: equalizerBands ?? this.equalizerBands,
      indexedFolders: indexedFolders ?? this.indexedFolders,
      listenerName: listenerName ?? this.listenerName,
    );
  }
}

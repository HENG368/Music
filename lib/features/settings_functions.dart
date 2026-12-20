import '../model/app_settings.dart';

/// Settings search, equalizer presets/bands, and indexed folder helpers.

const Map<String, List<double>> equalizerPresets = {
  'Balanced': [0.0, 1.5, 0.5, 1.0, 2.0],
  'Bass Boost': [5.0, 3.5, 0.5, -0.5, 1.0],
  'Vocal': [-1.5, 0.5, 3.5, 4.0, 1.5],
  'Late Night': [2.5, 1.0, -1.0, 0.5, -1.5],
};

const List<String> equalizerFrequencyLabels = [
  '60Hz',
  '230Hz',
  '910Hz',
  '3.6kHz',
  '14kHz',
];

bool matchesSettingQuery({
  required String query,
  required String title,
  required String subtitle,
}) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return true;
  }
  return title.toLowerCase().contains(normalized) ||
      subtitle.toLowerCase().contains(normalized);
}

AppSettings applyEqualizerPreset(AppSettings settings, String presetName) {
  final bands = equalizerPresets[presetName];
  if (bands == null) {
    return settings;
  }
  return settings.copyWith(
    equalizerPreset: presetName,
    equalizerBands: List<double>.from(bands),
  );
}

AppSettings updateEqualizerBandValue(
  AppSettings settings, {
  required int bandIndex,
  required double value,
  double minDb = -6.0,
  double maxDb = 6.0,
}) {
  if (bandIndex < 0 || bandIndex >= settings.equalizerBands.length) {
    return settings;
  }
  final updated = List<double>.from(settings.equalizerBands);
  updated[bandIndex] = value.clamp(minDb, maxDb).toDouble();
  return settings.copyWith(
    equalizerPreset: 'Custom',
    equalizerBands: updated,
  );
}

AppSettings addIndexedFolderPath(AppSettings settings, String folderPath) {
  final trimmed = folderPath.trim();
  if (trimmed.isEmpty || settings.indexedFolders.contains(trimmed)) {
    return settings;
  }
  return settings.copyWith(
    indexedFolders: [...settings.indexedFolders, trimmed],
  );
}

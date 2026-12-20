import 'package:flutter_test/flutter_test.dart';
import 'package:listen_your_self/features/settings_functions.dart';
import 'package:listen_your_self/model/app_settings.dart';

void main() {
  group('matchesSettingQuery', () {
    test('matches title or subtitle case-insensitively', () {
      expect(
        matchesSettingQuery(
          query: '',
          title: 'Gapless playback',
          subtitle: 'Play tracks without silence',
        ),
        isTrue,
      );
      expect(
        matchesSettingQuery(
          query: 'SILENCE',
          title: 'Gapless playback',
          subtitle: 'Play tracks without silence',
        ),
        isTrue,
      );
      expect(
        matchesSettingQuery(
          query: 'equalizer',
          title: 'Gapless playback',
          subtitle: 'Play tracks without silence',
        ),
        isFalse,
      );
    });
  });

  group('equalizer functions', () {
    test('applyEqualizerPreset updates preset name and band values', () {
      const initial = AppSettings();
      final bass = applyEqualizerPreset(initial, 'Bass Boost');
      expect(bass.equalizerPreset, 'Bass Boost');
      expect(bass.equalizerBands, equalizerPresets['Bass Boost']);

      final unknown = applyEqualizerPreset(initial, 'Nonexistent');
      expect(unknown.equalizerPreset, initial.equalizerPreset);
    });

    test('updateEqualizerBandValue clamps value and marks preset as Custom', () {
      const initial = AppSettings();
      final updated = updateEqualizerBandValue(
        initial,
        bandIndex: 0,
        value: 9.5,
      );
      expect(updated.equalizerPreset, 'Custom');
      expect(updated.equalizerBands[0], 6.0);

      final clampedLow = updateEqualizerBandValue(
        updated,
        bandIndex: 1,
        value: -12.0,
      );
      expect(clampedLow.equalizerBands[1], -6.0);

      final invalidIndex = updateEqualizerBandValue(
        initial,
        bandIndex: 99,
        value: 2.0,
      );
      expect(invalidIndex.equalizerPreset, initial.equalizerPreset);
    });
  });

  group('addIndexedFolderPath', () {
    test('adds new folder path and ignores blank or duplicate paths', () {
      const initial = AppSettings(indexedFolders: ['/Music/Offline']);
      final added = addIndexedFolderPath(initial, ' /Music/FLAC ');
      expect(added.indexedFolders, ['/Music/Offline', '/Music/FLAC']);

      final duplicate = addIndexedFolderPath(added, '/Music/FLAC');
      expect(duplicate.indexedFolders, ['/Music/Offline', '/Music/FLAC']);

      final blank = addIndexedFolderPath(added, '   ');
      expect(blank.indexedFolders, ['/Music/Offline', '/Music/FLAC']);
    });
  });
}

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:listen_your_self/service/music_controller.dart';
import 'package:listen_your_self/theme/app_theme.dart';

void main() {
  group('MusicController', () {
    late MusicController controller;

    setUp(() {
      controller = MusicController(loadPersisted: false, random: Random(7));
    });

    tearDown(() {
      controller.dispose();
    });

    test('initializes with prototype catalog, Midnight City, and Up Next queue', () {
      expect(controller.songs.length, 12);
      expect(controller.currentSong?.title, 'Midnight City');
      expect(controller.isPlaying, isFalse);
      expect(controller.upNextSongs.map((s) => s.title), [
        'Weightless',
        'Sunset Lover',
        'Holocene',
      ]);
      expect(controller.playlists.map((p) => p.name), [
        'Study Focus',
        'Morning Run',
      ]);
    });

    test('toggles playback, seeks within bounds, and clamps volume', () async {
      await controller.togglePlayback();
      expect(controller.isPlaying, isTrue);

      await controller.seek(const Duration(minutes: 2));
      expect(controller.position, const Duration(minutes: 2));

      await controller.seek(const Duration(minutes: 99));
      expect(controller.position, controller.duration);

      await controller.setVolume(1.5);
      expect(controller.volume, 1.0);

      await controller.setVolume(-0.4);
      expect(controller.volume, 0.0);

      await controller.togglePlayback();
      expect(controller.isPlaying, isFalse);
    });

    test('advances through queue on playNext and restarts track on playPrevious after 4s', () async {
      await controller.playNext();
      expect(controller.currentSong?.title, 'Weightless');
      expect(controller.upNextSongs.length, 2);

      await controller.seek(const Duration(seconds: 10));
      await controller.playPrevious();
      expect(controller.currentSong?.title, 'Weightless');
      expect(controller.position, Duration.zero);

      await controller.playPrevious();
      expect(controller.currentSong?.title, 'Midnight City');
    });

    test('manages queue reorder, add, remove, and reset', () {
      controller.reorderQueue(0, 2);
      expect(controller.upNextSongs.map((s) => s.title), [
        'Sunset Lover',
        'Holocene',
        'Weightless',
      ]);

      final yellow = controller.songById('yellow')!;
      controller.addToQueue(yellow);
      expect(controller.upNextSongs.last.id, 'yellow');

      controller.removeFromQueueAt(0);
      expect(controller.upNextSongs.first.title, 'Holocene');

      controller.resetQueue();
      expect(controller.upNextSongs.length, 3);
      expect(
        controller.upNextSongs.any((s) => s.id == controller.currentSong?.id),
        isFalse,
      );
    });

    test('creates, renames, populates, and deletes playlists', () {
      final created = controller.createPlaylist(
        'Coding Beats',
        initialSongIds: ['intro'],
      );
      expect(controller.playlistById(created.id)?.name, 'Coding Beats');

      controller.addSongToPlaylist(created.id, 'holocene');
      expect(
        controller.songsForPlaylist(controller.playlistById(created.id)!).length,
        2,
      );

      controller.renamePlaylist(created.id, 'Late Night Coding');
      expect(controller.playlistById(created.id)?.name, 'Late Night Coding');

      controller.removeSongFromPlaylist(created.id, 'intro');
      expect(
        controller.playlistById(created.id)?.songIds,
        ['holocene'],
      );

      controller.deletePlaylist(created.id);
      expect(controller.playlistById(created.id), isNull);
    });

    test('toggles likes and updates settings, equalizer, and shuffle/repeat', () async {
      final initialLiked = controller.isLiked('intro');
      controller.toggleLike('intro');
      expect(controller.isLiked('intro'), !initialLiked);

      controller.toggleShuffle();
      expect(controller.isShuffle, isTrue);

      expect(controller.repeatMode, TrackRepeatMode.all);
      controller.cycleRepeatMode();
      expect(controller.repeatMode, TrackRepeatMode.one);
      controller.cycleRepeatMode();
      expect(controller.repeatMode, TrackRepeatMode.off);

      await controller.setListenerName('  Sora  ');
      expect(controller.settings.listenerName, 'Sora');

      controller.selectEqualizerPreset('Vocal');
      expect(controller.settings.equalizerPreset, 'Vocal');

      controller.setEqualizerBand(0, 4.0);
      expect(controller.settings.equalizerPreset, 'Custom');
      expect(controller.settings.equalizerBands[0], 4.0);

      await controller.updateSettings(
        controller.settings.copyWith(themeOption: AppThemeOption.light),
      );
      expect(controller.settings.themeOption, AppThemeOption.light);
    });
  });
}

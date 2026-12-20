import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listen_your_self/features/library_functions.dart';
import 'package:listen_your_self/model/song.dart';

void main() {
  const sampleSongs = [
    Song(
      id: '1',
      title: 'Yesterday',
      artist: 'The Beatles',
      genre: 'Rock',
      duration: Duration(minutes: 2, seconds: 5),
      artColor: Color(0xFF8E7F52),
    ),
    Song(
      id: '2',
      title: 'Midnight City',
      artist: 'M83',
      genre: 'Pop',
      duration: Duration(minutes: 3, seconds: 45),
      artColor: Color(0xFF7C54A8),
    ),
    Song(
      id: '3',
      title: 'Sunset Lover',
      artist: 'Petit Biscuit',
      genre: 'Chill',
      duration: Duration(minutes: 3, seconds: 57),
      artColor: Color(0xFFC07A56),
    ),
  ];

  group('filterLibrarySongs', () {
    test('returns all songs when query is empty and genre is All', () {
      final result = filterLibrarySongs(sampleSongs);
      expect(result.length, 3);
    });

    test('filters by genre', () {
      final chillSongs = filterLibrarySongs(sampleSongs, genre: 'Chill');
      expect(chillSongs.map((s) => s.id), ['3']);
    });

    test('matches query case-insensitively across title, artist, and genre', () {
      expect(
        filterLibrarySongs(sampleSongs, query: 'BEA').map((s) => s.id),
        ['1'],
      );
      expect(
        filterLibrarySongs(sampleSongs, query: 'midnight').map((s) => s.id),
        ['2'],
      );
      expect(
        filterLibrarySongs(sampleSongs, query: 'chill').map((s) => s.id),
        ['3'],
      );
    });

    test('returns empty list when no song matches query and genre', () {
      expect(filterLibrarySongs(sampleSongs, query: 'zzzqqq'), isEmpty);
      expect(
        filterLibrarySongs(sampleSongs, query: 'Beatles', genre: 'Pop'),
        isEmpty,
      );
    });
  });

  group('toggleLikedSongId', () {
    test('adds and removes song id without mutating input set', () {
      final original = {'1'};
      final added = toggleLikedSongId(original, '2');
      expect(added, {'1', '2'});
      expect(original, {'1'});

      final removed = toggleLikedSongId(added, '1');
      expect(removed, {'2'});
    });
  });

  group('buildSongFromLocalPath', () {
    test('creates a local Song with extracted title and deterministic art color', () {
      final song = buildSongFromLocalPath('/Music/Downloads/Ocean Eyes.flac');
      expect(song.title, 'Ocean Eyes');
      expect(song.artist, 'Local file');
      expect(song.isLocalFile, isTrue);
      expect(song.path, '/Music/Downloads/Ocean Eyes.flac');
      expect(defaultArtworkPalette, contains(song.artColor));
    });
  });

  group('recordRecentlyPlayedId', () {
    test('moves played song to the front without duplicates and enforces maxItems', () {
      final updated = recordRecentlyPlayedId(
        ['a', 'b', 'c', 'd'],
        'c',
        maxItems: 3,
      );
      expect(updated, ['c', 'a', 'b']);
    });
  });
}

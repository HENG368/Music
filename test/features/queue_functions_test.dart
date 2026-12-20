import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listen_your_self/features/queue_functions.dart';
import 'package:listen_your_self/model/song.dart';

void main() {
  const songs = [
    Song(
      id: 'a',
      title: 'Track A',
      artist: 'Artist 1',
      genre: 'Pop',
      duration: Duration(minutes: 3),
      artColor: Color(0xFF7C54A8),
    ),
    Song(
      id: 'b',
      title: 'Track B',
      artist: 'Artist 2',
      genre: 'Rock',
      duration: Duration(minutes: 4),
      artColor: Color(0xFF457B87),
    ),
    Song(
      id: 'c',
      title: 'Track C',
      artist: 'Artist 3',
      genre: 'Chill',
      duration: Duration(minutes: 5),
      artColor: Color(0xFFC07A56),
    ),
    Song(
      id: 'd',
      title: 'Track D',
      artist: 'Artist 4',
      genre: 'Pop',
      duration: Duration(minutes: 2),
      artColor: Color(0xFF8E7F52),
    ),
  ];

  group('nextRepeatMode', () {
    test('cycles off -> all -> one -> off', () {
      expect(nextRepeatMode(TrackRepeatMode.off), TrackRepeatMode.all);
      expect(nextRepeatMode(TrackRepeatMode.all), TrackRepeatMode.one);
      expect(nextRepeatMode(TrackRepeatMode.one), TrackRepeatMode.off);
    });
  });

  group('queue list operations', () {
    test('adds unique song IDs and ignores duplicates', () {
      final queue = addSongIdToQueueList(['a', 'b'], 'c');
      expect(queue, ['a', 'b', 'c']);
      expect(addSongIdToQueueList(queue, 'b'), ['a', 'b', 'c']);
    });

    test('removes item at valid index and ignores out-of-range index', () {
      expect(removeQueueItemAtIndex(['a', 'b', 'c'], 1), ['a', 'c']);
      expect(removeQueueItemAtIndex(['a', 'b'], 5), ['a', 'b']);
      expect(removeQueueItemAtIndex(['a', 'b'], -1), ['a', 'b']);
    });

    test('reorders queue items cleanly', () {
      expect(reorderQueueIds(['a', 'b', 'c'], 0, 2), ['b', 'c', 'a']);
      expect(reorderQueueIds(['a', 'b', 'c'], 2, 0), ['c', 'a', 'b']);
      expect(reorderQueueIds(['a', 'b'], 0, 9), ['a', 'b']);
    });

    test('builds default queue excluding current song', () {
      final defaults = buildDefaultQueueIds(
        allSongs: songs,
        currentSongId: 'b',
        maxItems: 2,
      );
      expect(defaults, ['a', 'c']);
    });

    test('builds queue from playback context after active song', () {
      final contextQueue = buildQueueFromContext(
        contextSongs: songs,
        activeSongId: 'b',
      );
      expect(contextQueue, ['c', 'd']);
    });
  });

  group('pickNextSongId & pickPreviousSongId', () {
    test('prefers queued song when shuffle is off', () {
      final next = pickNextSongId(
        allSongs: songs,
        queueIds: ['d', 'c'],
        currentSongId: 'a',
        isShuffle: false,
      );
      expect(next, 'd');
    });

    test('wraps to first song when at end of library with empty queue', () {
      final next = pickNextSongId(
        allSongs: songs,
        queueIds: const [],
        currentSongId: 'd',
        isShuffle: false,
      );
      expect(next, 'a');
    });

    test('picks a different song when shuffle is enabled', () {
      final next = pickNextSongId(
        allSongs: songs,
        queueIds: const [],
        currentSongId: 'a',
        isShuffle: true,
        random: Random(42),
      );
      expect(next, isNotNull);
      expect(next, isNot('a'));
    });

    test('picks most recent history track or wraps backward', () {
      expect(
        pickPreviousSongId(
          allSongs: songs,
          historyIds: ['c', 'b'],
          currentSongId: 'a',
        ),
        'b',
      );
      expect(
        pickPreviousSongId(
          allSongs: songs,
          historyIds: const [],
          currentSongId: 'a',
        ),
        'd',
      );
    });
  });
}

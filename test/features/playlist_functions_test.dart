import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listen_your_self/features/playlist_functions.dart';
import 'package:listen_your_self/model/playlist.dart';
import 'package:listen_your_self/model/song.dart';

void main() {
  const songs = [
    Song(
      id: 's1',
      title: 'Weightless',
      artist: 'Marconi Union',
      genre: 'Chill',
      duration: Duration(minutes: 8, seconds: 9),
      artColor: Color(0xFF467E87),
    ),
    Song(
      id: 's2',
      title: 'Intro',
      artist: 'The xx',
      genre: 'Chill',
      duration: Duration(minutes: 2, seconds: 7),
      artColor: Color(0xFF6E6888),
    ),
    Song(
      id: 's3',
      title: 'Holocene',
      artist: 'Bon Iver',
      genre: 'Chill',
      duration: Duration(minutes: 5, seconds: 36),
      artColor: Color(0xFF9B5F66),
    ),
  ];

  const basePlaylists = [
    Playlist(
      id: 'study',
      name: 'Study Focus',
      artColor: Color(0xFF557594),
      songIds: ['s1', 's2'],
    ),
    Playlist(
      id: 'liked',
      name: 'Liked Songs',
      artColor: Color(0xFF7C54A8),
      songIds: [],
      isSystem: true,
    ),
  ];

  group('createPlaylistItem', () {
    test('trims name and falls back to Untitled Playlist when blank', () {
      final named = createPlaylistItem(
        id: 'p1',
        name: '  Road Trip  ',
        existingCount: 2,
        initialSongIds: ['s1'],
      );
      expect(named.name, 'Road Trip');
      expect(named.songIds, ['s1']);

      final blank = createPlaylistItem(
        id: 'p2',
        name: '   ',
        existingCount: 3,
      );
      expect(blank.name, 'Untitled Playlist');
    });
  });

  group('playlist list mutations', () {
    test('renames matching playlist and ignores blank names', () {
      final renamed = renamePlaylistInList(basePlaylists, 'study', 'Deep Work');
      expect(renamed.first.name, 'Deep Work');

      final unchanged = renamePlaylistInList(basePlaylists, 'study', '   ');
      expect(unchanged.first.name, 'Study Focus');
    });

    test('deletes user playlists but protects system playlists', () {
      final afterDeleteUser = deletePlaylistFromList(basePlaylists, 'study');
      expect(afterDeleteUser.map((p) => p.id), ['liked']);

      final afterDeleteSystem = deletePlaylistFromList(basePlaylists, 'liked');
      expect(afterDeleteSystem.length, 2);
    });

    test('adds song once and removes song cleanly', () {
      final added = addSongToPlaylistList(basePlaylists, 'study', 's3');
      expect(added.first.songIds, ['s1', 's2', 's3']);

      final duplicateIgnored = addSongToPlaylistList(added, 'study', 's3');
      expect(duplicateIgnored.first.songIds, ['s1', 's2', 's3']);

      final removed = removeSongFromPlaylistList(added, 'study', 's2');
      expect(removed.first.songIds, ['s1', 's3']);
    });
  });

  group('resolveSongsForPlaylist & filterPlaylistSongs', () {
    test('resolves liked system playlist from likedSongIds set', () {
      final likedSongs = resolveSongsForPlaylist(
        playlist: basePlaylists[1],
        allSongs: songs,
        likedSongIds: {'s1', 's3'},
      );
      expect(likedSongs.map((s) => s.id), ['s1', 's3']);
    });

    test('resolves user playlist songs in playlist order', () {
      final studySongs = resolveSongsForPlaylist(
        playlist: basePlaylists[0],
        allSongs: songs,
        likedSongIds: const {},
      );
      expect(studySongs.map((s) => s.id), ['s1', 's2']);
    });

    test('filters playlist songs by title or artist', () {
      expect(
        filterPlaylistSongs(songs, 'bon iver').map((s) => s.id),
        ['s3'],
      );
      expect(
        filterPlaylistSongs(songs, 'intro').map((s) => s.id),
        ['s2'],
      );
      expect(filterPlaylistSongs(songs, '').length, 3);
    });
  });
}

import 'package:flutter/material.dart';

import '../model/playlist.dart';
import '../model/song.dart';
import 'library_functions.dart';

/// Pure playlist operations: create, rename, add/remove songs, filter, resolve.

Playlist createPlaylistItem({
  required String id,
  required String name,
  required int existingCount,
  List<String> initialSongIds = const [],
  List<Color> palette = defaultArtworkPalette,
}) {
  final trimmed = name.trim();
  final color = palette[existingCount % palette.length];
  return Playlist(
    id: id,
    name: trimmed.isEmpty ? 'Untitled Playlist' : trimmed,
    artColor: color,
    songIds: List<String>.from(initialSongIds),
  );
}

List<Playlist> renamePlaylistInList(
  List<Playlist> playlists,
  String playlistId,
  String newName,
) {
  final trimmed = newName.trim();
  if (trimmed.isEmpty) {
    return List<Playlist>.from(playlists);
  }
  return playlists
      .map(
        (playlist) => playlist.id == playlistId
            ? playlist.copyWith(name: trimmed)
            : playlist,
      )
      .toList();
}

List<Playlist> deletePlaylistFromList(
  List<Playlist> playlists,
  String playlistId,
) {
  return playlists
      .where((playlist) => playlist.id != playlistId || playlist.isSystem)
      .toList();
}

List<Playlist> addSongToPlaylistList(
  List<Playlist> playlists,
  String playlistId,
  String songId,
) {
  return playlists.map((playlist) {
    if (playlist.id != playlistId || playlist.songIds.contains(songId)) {
      return playlist;
    }
    return playlist.copyWith(songIds: [...playlist.songIds, songId]);
  }).toList();
}

List<Playlist> removeSongFromPlaylistList(
  List<Playlist> playlists,
  String playlistId,
  String songId,
) {
  return playlists.map((playlist) {
    if (playlist.id != playlistId) {
      return playlist;
    }
    return playlist.copyWith(
      songIds: playlist.songIds.where((id) => id != songId).toList(),
    );
  }).toList();
}

List<Song> resolveSongsForPlaylist({
  required Playlist playlist,
  required List<Song> allSongs,
  required Set<String> likedSongIds,
}) {
  if (playlist.isSystem && playlist.id == 'liked') {
    return allSongs
        .where((song) => likedSongIds.contains(song.id))
        .toList(growable: false);
  }
  final byId = {for (final song in allSongs) song.id: song};
  return playlist.songIds
      .map((id) => byId[id])
      .whereType<Song>()
      .toList(growable: false);
}

List<Song> filterPlaylistSongs(List<Song> songs, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return songs;
  }
  return songs
      .where(
        (song) =>
            song.title.toLowerCase().contains(normalized) ||
            song.artist.toLowerCase().contains(normalized),
      )
      .toList(growable: false);
}

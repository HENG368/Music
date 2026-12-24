import 'package:flutter/material.dart';

import '../model/song.dart';
import 'format_functions.dart';

/// Library search, genre filtering, liked toggling, and local song creation.

const List<Color> defaultArtworkPalette = [
  Color(0xFF7C54A8),
  Color(0xFF457B87),
  Color(0xFF8E7F52),
  Color(0xFF4E7B73),
  Color(0xFFC07A56),
  Color(0xFFA38344),
  Color(0xFF557594),
  Color(0xFF9B5F66),
];

const List<Song> defaultAppSongs = [
  Song(
    id: 'default_harleys_in_hawaii',
    title: 'Harleys In Hawaii',
    artist: 'Katy Perry',
    genre: 'Pop',
    duration: Duration(minutes: 3, seconds: 14),
    artColor: Color(0xFF7C54A8),
    path: 'assets/Katy Perry - Harleys In Hawaii (Official)(M4A_128K).m4a',
    isAsset: true,
  ),
  Song(
    id: 'default_i_will_survive',
    title: 'I Will Survive',
    artist: 'Demi Lovato',
    genre: 'Pop',
    duration: Duration(minutes: 4, seconds: 6),
    artColor: Color(0xFFC07A56),
    path: 'assets/I Will Survive(M4A_128K).m4a',
    isAsset: true,
  ),
  Song(
    id: 'default_hong_kong',
    title: 'Hong Kong (feat. 王菲季候風)',
    artist: 'The Weeknd',
    genre: 'Chill',
    duration: Duration(minutes: 3, seconds: 43),
    artColor: Color(0xFF457B87),
    path:
        'assets/The_Weeknd_Hong_Kong_feat_王菲季候風_Official_Music_VideoM4A_128K.m4a',
    isAsset: true,
  ),
  Song(
    id: 'default_mashup_jr_stit',
    title: 'Hate That I Made You Love Me (Mashup)',
    artist: 'Jr Stit',
    genre: 'Chill',
    duration: Duration(minutes: 3, seconds: 18),
    artColor: Color(0xFF9B5F66),
    path:
        'assets/HATE_THAT_I_MADE_YOU_LOVE_ME_X_LET_ME_LOVE_YOU_X_WE_DON_T_TALK_ANYMORE.m4a',
    isAsset: true,
  ),
];

List<Song> filterLibrarySongs(
  List<Song> songs, {
  String query = '',
  String genre = 'All',
}) {
  final normalized = query.trim().toLowerCase();
  return songs.where((song) {
    final matchesGenre = genre == 'All' || song.genre == genre;
    if (!matchesGenre) {
      return false;
    }
    if (normalized.isEmpty) {
      return true;
    }
    return song.title.toLowerCase().contains(normalized) ||
        song.artist.toLowerCase().contains(normalized) ||
        song.genre.toLowerCase().contains(normalized);
  }).toList(growable: false);
}

Set<String> toggleLikedSongId(Set<String> likedSongIds, String songId) {
  final updated = Set<String>.from(likedSongIds);
  if (!updated.add(songId)) {
    updated.remove(songId);
  }
  return updated;
}

Song buildSongFromLocalPath(
  String path, {
  List<Color> palette = defaultArtworkPalette,
}) {
  final cleanTitle = extractSongTitleFromPath(path);
  final color = palette[cleanTitle.hashCode.abs() % palette.length];
  return Song(
    id: 'local_${path.hashCode.abs()}',
    title: cleanTitle,
    artist: 'Local file',
    genre: 'Pop',
    duration: const Duration(minutes: 3, seconds: 30),
    artColor: color,
    path: path,
    isLocalFile: true,
  );
}

List<String> recordRecentlyPlayedId(
  List<String> currentRecentIds,
  String songId, {
  int maxItems = 10,
}) {
  final updated = currentRecentIds.where((id) => id != songId).toList();
  updated.insert(0, songId);
  if (updated.length > maxItems) {
    return updated.sublist(0, maxItems);
  }
  return updated;
}

import 'dart:math';

import '../model/song.dart';

/// Queue and playback-navigation helper functions.

enum TrackRepeatMode { off, all, one }

TrackRepeatMode nextRepeatMode(TrackRepeatMode current) {
  switch (current) {
    case TrackRepeatMode.off:
      return TrackRepeatMode.all;
    case TrackRepeatMode.all:
      return TrackRepeatMode.one;
    case TrackRepeatMode.one:
      return TrackRepeatMode.off;
  }
}

List<String> addSongIdToQueueList(List<String> queueIds, String songId) {
  if (queueIds.contains(songId)) {
    return List<String>.from(queueIds);
  }
  return [...queueIds, songId];
}

List<String> removeQueueItemAtIndex(List<String> queueIds, int index) {
  if (index < 0 || index >= queueIds.length) {
    return List<String>.from(queueIds);
  }
  final updated = List<String>.from(queueIds);
  updated.removeAt(index);
  return updated;
}

List<String> reorderQueueIds(
  List<String> queueIds,
  int oldIndex,
  int newIndex,
) {
  if (oldIndex < 0 ||
      oldIndex >= queueIds.length ||
      newIndex < 0 ||
      newIndex >= queueIds.length) {
    return List<String>.from(queueIds);
  }
  final updated = List<String>.from(queueIds);
  final moved = updated.removeAt(oldIndex);
  updated.insert(newIndex, moved);
  return updated;
}

List<String> buildDefaultQueueIds({
  required List<Song> allSongs,
  String? currentSongId,
  int maxItems = 3,
}) {
  return allSongs
      .where((song) => song.id != currentSongId)
      .take(maxItems)
      .map((song) => song.id)
      .toList();
}

List<String> buildQueueFromContext({
  required List<Song> contextSongs,
  required String activeSongId,
}) {
  final index = contextSongs.indexWhere((item) => item.id == activeSongId);
  final slice = index >= 0 ? contextSongs.sublist(index + 1) : contextSongs;
  return slice
      .where((item) => item.id != activeSongId)
      .map((item) => item.id)
      .toList();
}

String? pickNextSongId({
  required List<Song> allSongs,
  required List<String> queueIds,
  required String? currentSongId,
  required bool isShuffle,
  Random? random,
}) {
  if (allSongs.isEmpty) {
    return null;
  }
  if (queueIds.isNotEmpty && !isShuffle) {
    final queuedId = queueIds.first;
    if (allSongs.any((song) => song.id == queuedId)) {
      return queuedId;
    }
  }
  if (isShuffle && allSongs.length > 1) {
    final candidates = allSongs
        .where((song) => song.id != currentSongId)
        .toList(growable: false);
    final rng = random ?? Random();
    return candidates[rng.nextInt(candidates.length)].id;
  }
  final currentIndex = allSongs.indexWhere((s) => s.id == currentSongId);
  final nextIndex =
      currentIndex < 0 || currentIndex >= allSongs.length - 1 ? 0 : currentIndex + 1;
  return allSongs[nextIndex].id;
}

String? pickPreviousSongId({
  required List<Song> allSongs,
  required List<String> historyIds,
  required String? currentSongId,
}) {
  if (allSongs.isEmpty) {
    return null;
  }
  for (var i = historyIds.length - 1; i >= 0; i--) {
    final candidateId = historyIds[i];
    if (candidateId != currentSongId &&
        allSongs.any((song) => song.id == candidateId)) {
      return candidateId;
    }
  }
  final currentIndex = allSongs.indexWhere((s) => s.id == currentSongId);
  final prevIndex = currentIndex <= 0 ? allSongs.length - 1 : currentIndex - 1;
  return allSongs[prevIndex].id;
}

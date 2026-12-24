import 'package:flutter/material.dart';

import '../features/format_functions.dart';

class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.genre,
    required this.duration,
    required this.artColor,
    this.path,
    this.isLocalFile = false,
    this.isAsset = false,
  });

  final String id;
  final String title;
  final String artist;
  final String genre;
  final Duration duration;
  final Color artColor;
  final String? path;
  final bool isLocalFile;
  final bool isAsset;

  bool get hasAudioSource => (isLocalFile || isAsset) && path != null;

  String get formattedDuration => formatCompactDuration(duration);

  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? genre,
    Duration? duration,
    Color? artColor,
    String? path,
    bool? isLocalFile,
    bool? isAsset,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      genre: genre ?? this.genre,
      duration: duration ?? this.duration,
      artColor: artColor ?? this.artColor,
      path: path ?? this.path,
      isLocalFile: isLocalFile ?? this.isLocalFile,
      isAsset: isAsset ?? this.isAsset,
    );
  }
}

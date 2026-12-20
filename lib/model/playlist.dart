import 'package:flutter/material.dart';

class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    required this.artColor,
    required this.songIds,
    this.isSystem = false,
    this.genreTag,
  });

  final String id;
  final String name;
  final Color artColor;
  final List<String> songIds;
  final bool isSystem;
  final String? genreTag;

  Playlist copyWith({
    String? id,
    String? name,
    Color? artColor,
    List<String>? songIds,
    bool? isSystem,
    String? genreTag,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      artColor: artColor ?? this.artColor,
      songIds: songIds ?? this.songIds,
      isSystem: isSystem ?? this.isSystem,
      genreTag: genreTag ?? this.genreTag,
    );
  }
}

class RecommendedMix {
  const RecommendedMix({
    required this.id,
    required this.title,
    required this.genre,
    required this.songCountLabel,
    required this.artColor,
    required this.songIds,
  });

  final String id;
  final String title;
  final String genre;
  final String songCountLabel;
  final Color artColor;
  final List<String> songIds;
}

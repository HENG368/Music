import 'package:flutter/material.dart';

import '../service/music_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  late String _query;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final music = MusicScope.of(context);
    final colors = context.appColors;
    final matches = music.filterSongs(query: _query);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.chevron_left_rounded,
                      color: colors.textPrimary,
                      size: 28,
                    ),
                    tooltip: 'Back',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      onChanged: (value) => setState(() => _query = value),
                      style: TextStyle(color: colors.textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search title or artist...',
                        hintStyle: TextStyle(
                          color: colors.textMuted,
                          fontSize: 13.5,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: colors.textMuted,
                        ),
                        filled: true,
                        fillColor: colors.surfaceInput,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () {
                      if (_query.isNotEmpty) {
                        _controller.clear();
                        setState(() => _query = '');
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    icon: Icon(
                      Icons.close_rounded,
                      color: colors.textSecondary,
                      size: 20,
                    ),
                    tooltip: 'Clear search',
                  ),
                ],
              ),
            ),
            if (music.songs.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 64,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colors.border.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.library_music_outlined,
                        size: 34,
                        color: colors.textMuted,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No songs available',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Import local audio files from your Library to search them here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (matches.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 64,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colors.border.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 34,
                        color: colors.textMuted,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No results found',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Try another song title or artist.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                child: Text(
                  'MATCHING SONGS (${matches.length})',
                  style: TextStyle(
                    color: colors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final song = matches[index];
                    return SongTile(
                      song: song,
                      onTap: () =>
                          music.playSong(song, queueContext: matches),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

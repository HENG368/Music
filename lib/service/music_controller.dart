import 'dart:async';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/library_functions.dart';
import '../features/permission_functions.dart';
import '../features/playlist_functions.dart';
import '../features/queue_functions.dart';
import '../features/settings_functions.dart';
import '../model/app_settings.dart';
import '../model/playlist.dart';
import '../model/song.dart';
import '../theme/app_theme.dart';
import 'audio_permission_service.dart';

export '../features/permission_functions.dart' show AudioAccessStatus;
export '../features/queue_functions.dart' show TrackRepeatMode;

class MusicController extends ChangeNotifier {
  MusicController({
    bool loadPersisted = true,
    Random? random,
    AudioPermissionService? permissionService,
    List<Song>? initialSongs,
    List<Playlist> initialPlaylists = const [],
    List<RecommendedMix> initialRecommendedMixes = const [],
    Set<String> initialLikedSongIds = const {},
    List<String> initialRecentlyPlayedIds = const [],
    List<String>? initialQueueSongIds,
    String? initialCurrentSongId,
  })  : _random = random ?? Random(),
        _permissionService =
            permissionService ?? const DeviceAudioPermissionService() {
    _initializeData(
      initialSongs: initialSongs,
      initialPlaylists: initialPlaylists,
      initialRecommendedMixes: initialRecommendedMixes,
      initialLikedSongIds: initialLikedSongIds,
      initialRecentlyPlayedIds: initialRecentlyPlayedIds,
      initialQueueSongIds: initialQueueSongIds,
      initialCurrentSongId: initialCurrentSongId,
    );
    if (loadPersisted) {
      unawaited(_loadPersistedState());
    }
  }

  static const _prefsLocalPathsKey = 'local_music_paths';
  static const _prefsGaplessKey = 'settings_gapless';
  static const _prefsResumeKey = 'settings_resume';
  static const _prefsCrossfadeKey = 'settings_crossfade';
  static const _prefsThemeKey = 'settings_theme';
  static const _prefsEqPresetKey = 'settings_eq_preset';
  static const _prefsListenerNameKey = 'settings_listener_name';

  final Random _random;
  final AudioPermissionService _permissionService;
  AudioPlayer? _audioPlayer;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  Timer? _simTimer;

  final List<Song> _songs = [];
  Set<String> _likedSongIds = {};
  List<Playlist> _playlists = [];
  final List<RecommendedMix> _recommendedMixes = [];
  List<String> _recentlyPlayedIds = [];
  List<String> _queueSongIds = [];
  final List<String> _historyIds = [];

  Song? _currentSong;
  String? _loadedAudioSongId;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _volume = 0.72;
  bool _isShuffle = false;
  TrackRepeatMode _repeatMode = TrackRepeatMode.all;
  String? _statusMessage;
  AppSettings _settings = const AppSettings();
  AudioAccessStatus _audioAccessStatus = AudioAccessStatus.unknown;

  // Getters
  List<Song> get songs => List.unmodifiable(_songs);
  List<Playlist> get playlists => List.unmodifiable(_playlists);
  List<RecommendedMix> get recommendedMixes =>
      List.unmodifiable(_recommendedMixes);
  AppSettings get settings => _settings;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  double get volume => _volume;
  bool get isShuffle => _isShuffle;
  TrackRepeatMode get repeatMode => _repeatMode;
  String? get statusMessage => _statusMessage;
  AudioAccessStatus get audioAccessStatus => _audioAccessStatus;

  List<String> get genres => const ['All', 'Pop', 'Rock', 'Chill'];

  List<Song> get recentlyPlayedSongs => _recentlyPlayedIds
      .map(songById)
      .whereType<Song>()
      .toList(growable: false);

  List<Song> get likedSongs => _songs
      .where((song) => _likedSongIds.contains(song.id))
      .toList(growable: false);

  List<Song> get upNextSongs =>
      _queueSongIds.map(songById).whereType<Song>().toList(growable: false);

  int get likedCount => _likedSongIds.length;

  Song? songById(String id) {
    for (final song in _songs) {
      if (song.id == id) {
        return song;
      }
    }
    return null;
  }

  bool isLiked(String songId) => _likedSongIds.contains(songId);

  List<Song> songsForPlaylist(Playlist playlist) {
    return resolveSongsForPlaylist(
      playlist: playlist,
      allSongs: _songs,
      likedSongIds: _likedSongIds,
    );
  }

  List<Song> filterSongs({String query = '', String genre = 'All'}) {
    return filterLibrarySongs(_songs, query: query, genre: genre);
  }

  void _initializeData({
    required List<Song>? initialSongs,
    required List<Playlist> initialPlaylists,
    required List<RecommendedMix> initialRecommendedMixes,
    required Set<String> initialLikedSongIds,
    required List<String> initialRecentlyPlayedIds,
    required List<String>? initialQueueSongIds,
    required String? initialCurrentSongId,
  }) {
    final usesDefaultSongs = initialSongs == null;
    _songs.addAll(initialSongs ?? defaultAppSongs);
    _likedSongIds = Set<String>.from(initialLikedSongIds);
    _recentlyPlayedIds = List<String>.from(initialRecentlyPlayedIds);
    _recommendedMixes.addAll(initialRecommendedMixes);
    _playlists = List<Playlist>.from(initialPlaylists);

    if (initialCurrentSongId != null) {
      _currentSong = songById(initialCurrentSongId);
    } else if (usesDefaultSongs && _songs.isNotEmpty) {
      _currentSong = _songs.first;
    } else {
      _currentSong = null;
    }

    if (initialQueueSongIds != null) {
      _queueSongIds = List<String>.from(initialQueueSongIds);
    } else if (usesDefaultSongs && _songs.isNotEmpty) {
      _queueSongIds = buildDefaultQueueIds(
        allSongs: _songs,
        currentSongId: _currentSong?.id,
      );
    } else {
      _queueSongIds = [];
    }

    _duration = _currentSong?.duration ?? Duration.zero;
    _position = Duration.zero;
  }

  Future<void> _loadPersistedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPaths = prefs.getStringList(_prefsLocalPathsKey) ?? const [];
      for (final path in savedPaths) {
        if (_songs.any((song) => song.path == path)) {
          continue;
        }
        _songs.add(buildSongFromLocalPath(path));
      }

      final themeName = prefs.getString(_prefsThemeKey);
      final themeOption = AppThemeOption.values.firstWhere(
        (option) => option.name == themeName,
        orElse: () => AppThemeOption.dark,
      );

      _settings = _settings.copyWith(
        gaplessPlayback: prefs.getBool(_prefsGaplessKey) ?? true,
        resumePlayback: prefs.getBool(_prefsResumeKey) ?? true,
        crossfade: prefs.getBool(_prefsCrossfadeKey) ?? false,
        themeOption: themeOption,
        equalizerPreset: prefs.getString(_prefsEqPresetKey) ?? 'Balanced',
        listenerName: prefs.getString(_prefsListenerNameKey) ?? '',
      );
      notifyListeners();
    } catch (_) {
      // Ignore storage initialization failures in restricted environments.
    }
  }

  AudioPlayer _ensureAudioPlayer() {
    if (_audioPlayer != null) {
      return _audioPlayer!;
    }
    final player = AudioPlayer();
    _audioPlayer = player;
    _positionSub = player.positionStream.listen((pos) {
      if (_currentSong?.hasAudioSource == true) {
        _position = pos;
        notifyListeners();
      }
    });
    _durationSub = player.durationStream.listen((dur) {
      if (_currentSong?.hasAudioSource == true && dur != null) {
        _duration = dur;
        notifyListeners();
      }
    });
    _playerStateSub = player.playerStateStream.listen((state) {
      if (_currentSong?.hasAudioSource == true) {
        _isPlaying = state.playing;
        if (state.processingState == ProcessingState.completed) {
          unawaited(_handleTrackCompleted());
        } else {
          notifyListeners();
        }
      }
    });
    return player;
  }

  void _stopSimulation() {
    _simTimer?.cancel();
    _simTimer = null;
  }

  void _startSimulation() {
    _stopSimulation();
    _simTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isPlaying) {
        return;
      }
      final nextPos = _position + const Duration(seconds: 1);
      if (nextPos >= _duration) {
        unawaited(_handleTrackCompleted());
      } else {
        _position = nextPos;
        notifyListeners();
      }
    });
  }

  Future<void> playSong(
    Song song, {
    List<Song>? queueContext,
    Duration initialPosition = Duration.zero,
  }) async {
    if (_currentSong != null && _currentSong!.id != song.id) {
      _historyIds.add(_currentSong!.id);
    }

    _currentSong = song;
    _position = initialPosition;
    _duration = song.duration;
    _statusMessage = null;
    _recentlyPlayedIds = recordRecentlyPlayedId(_recentlyPlayedIds, song.id);

    if (queueContext != null && queueContext.isNotEmpty) {
      _queueSongIds = buildQueueFromContext(
        contextSongs: queueContext,
        activeSongId: song.id,
      );
    }

    if (song.hasAudioSource) {
      _stopSimulation();
      try {
        final player = _ensureAudioPlayer();
        await player.stop();
        if (song.isAsset) {
          await player.setAsset(song.path!);
        } else {
          await player.setFilePath(song.path!);
        }
        _loadedAudioSongId = song.id;
        if (initialPosition > Duration.zero) {
          await player.seek(initialPosition);
        }
        await player.setVolume(_volume);
        _isPlaying = true;
        notifyListeners();
        unawaited(player.play());
      } catch (error) {
        _loadedAudioSongId = null;
        _isPlaying = false;
        _statusMessage = 'Could not play "${song.title}": $error';
        notifyListeners();
      }
    } else {
      _loadedAudioSongId = null;
      try {
        await _audioPlayer?.pause();
      } catch (_) {}
      _isPlaying = true;
      _startSimulation();
      notifyListeners();
    }
  }

  Future<void> playPlaylist(List<Song> tracks) async {
    if (tracks.isEmpty) {
      return;
    }
    await playSong(tracks.first, queueContext: tracks);
  }

  Future<void> togglePlayback() async {
    if (_currentSong == null) {
      if (_songs.isNotEmpty) {
        await playSong(_songs.first);
      }
      return;
    }

    if (_currentSong!.hasAudioSource) {
      if (_loadedAudioSongId != _currentSong!.id) {
        await playSong(_currentSong!, initialPosition: _position);
        return;
      }
      final player = _ensureAudioPlayer();
      if (_isPlaying) {
        await player.pause();
        _isPlaying = false;
      } else {
        if (player.processingState == ProcessingState.completed) {
          await player.seek(Duration.zero);
        }
        _isPlaying = true;
        unawaited(player.play());
      }
      notifyListeners();
      return;
    }

    _isPlaying = !_isPlaying;
    if (_isPlaying) {
      if (_position >= _duration) {
        _position = Duration.zero;
      }
      _startSimulation();
    } else {
      _stopSimulation();
    }
    notifyListeners();
  }

  Future<void> seek(Duration target) async {
    final clampedMs = target.inMilliseconds.clamp(0, _duration.inMilliseconds);
    _position = Duration(milliseconds: clampedMs);
    if (_currentSong?.hasAudioSource == true &&
        _loadedAudioSongId == _currentSong!.id) {
      try {
        await _audioPlayer?.seek(_position);
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0);
    try {
      await _audioPlayer?.setVolume(_volume);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _handleTrackCompleted() async {
    if (_currentSong == null) {
      return;
    }
    if (_repeatMode == TrackRepeatMode.one) {
      await seek(Duration.zero);
      if (!_isPlaying) {
        await togglePlayback();
      }
      return;
    }
    if (_queueSongIds.isNotEmpty ||
        _repeatMode == TrackRepeatMode.all ||
        _isShuffle) {
      await playNext();
    } else {
      _isPlaying = false;
      _stopSimulation();
      _position = _duration;
      notifyListeners();
    }
  }

  Future<void> playNext() async {
    final nextId = pickNextSongId(
      allSongs: _songs,
      queueIds: _queueSongIds,
      currentSongId: _currentSong?.id,
      isShuffle: _isShuffle,
      random: _random,
    );
    if (nextId == null) {
      return;
    }
    if (!_isShuffle && _queueSongIds.isNotEmpty && _queueSongIds.first == nextId) {
      _queueSongIds = removeQueueItemAtIndex(_queueSongIds, 0);
    }
    final nextSong = songById(nextId);
    if (nextSong != null) {
      await playSong(nextSong);
    }
  }

  Future<void> playPrevious() async {
    if (_songs.isEmpty) {
      return;
    }
    if (_position > const Duration(seconds: 4)) {
      await seek(Duration.zero);
      return;
    }
    final prevId = pickPreviousSongId(
      allSongs: _songs,
      historyIds: _historyIds,
      currentSongId: _currentSong?.id,
    );
    if (prevId == null) {
      return;
    }
    _historyIds.remove(prevId);
    final prevSong = songById(prevId);
    if (prevSong != null) {
      _currentSong = prevSong;
      await playSong(prevSong);
    }
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    _repeatMode = nextRepeatMode(_repeatMode);
    notifyListeners();
  }

  void toggleLike(String songId) {
    _likedSongIds = toggleLikedSongId(_likedSongIds, songId);
    notifyListeners();
  }

  // Queue operations
  void addToQueue(Song song) {
    final updated = addSongIdToQueueList(_queueSongIds, song.id);
    if (updated.length != _queueSongIds.length) {
      _queueSongIds = updated;
      notifyListeners();
    }
  }

  void removeFromQueueAt(int index) {
    final updated = removeQueueItemAtIndex(_queueSongIds, index);
    if (updated.length != _queueSongIds.length) {
      _queueSongIds = updated;
      notifyListeners();
    }
  }

  void reorderQueue(int oldIndex, int newIndex) {
    _queueSongIds = reorderQueueIds(_queueSongIds, oldIndex, newIndex);
    notifyListeners();
  }

  void resetQueue() {
    _queueSongIds = buildDefaultQueueIds(
      allSongs: _songs,
      currentSongId: _currentSong?.id,
    );
    notifyListeners();
  }

  // Playlist operations
  Playlist createPlaylist(
    String name, {
    List<String> initialSongIds = const [],
  }) {
    final playlist = createPlaylistItem(
      id: 'pl_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      existingCount: _playlists.length,
      initialSongIds: initialSongIds,
    );
    _playlists = [..._playlists, playlist];
    notifyListeners();
    return playlist;
  }

  void renamePlaylist(String playlistId, String newName) {
    _playlists = renamePlaylistInList(_playlists, playlistId, newName);
    notifyListeners();
  }

  void deletePlaylist(String playlistId) {
    _playlists = deletePlaylistFromList(_playlists, playlistId);
    notifyListeners();
  }

  void addSongToPlaylist(String playlistId, String songId) {
    if (playlistId == 'liked') {
      _likedSongIds = {..._likedSongIds, songId};
      notifyListeners();
      return;
    }
    _playlists = addSongToPlaylistList(_playlists, playlistId, songId);
    notifyListeners();
  }

  void removeSongFromPlaylist(String playlistId, String songId) {
    if (playlistId == 'liked') {
      _likedSongIds = _likedSongIds.where((id) => id != songId).toSet();
      notifyListeners();
      return;
    }
    _playlists = removeSongFromPlaylistList(_playlists, playlistId, songId);
    notifyListeners();
  }

  Playlist? playlistById(String id) {
    if (id == 'liked') {
      return Playlist(
        id: 'liked',
        name: 'Liked Songs',
        artColor: const Color(0xFF7C54A8),
        songIds: _likedSongIds.toList(growable: false),
        isSystem: true,
      );
    }
    for (final playlist in _playlists) {
      if (playlist.id == id) {
        return playlist;
      }
    }
    return null;
  }

  // Library import/remove
  Future<int> importLocalSongs() async {
    try {
      final picked = await FilePicker.pickFiles(type: FileType.audio);
      if (picked.isEmpty) {
        return 0;
      }
      var addedCount = 0;
      for (final file in picked) {
        final path = file.path;
        if (path == null || _songs.any((s) => s.path == path)) {
          continue;
        }
        _songs.insert(0, buildSongFromLocalPath(path));
        addedCount += 1;
      }
      if (addedCount > 0) {
        await _persistLocalPaths();
        notifyListeners();
      }
      return addedCount;
    } catch (error) {
      _statusMessage = 'Could not import audio: $error';
      notifyListeners();
      return 0;
    }
  }

  Future<void> removeSong(Song song) async {
    _songs.removeWhere((item) => item.id == song.id);
    _likedSongIds = _likedSongIds.where((id) => id != song.id).toSet();
    _recentlyPlayedIds =
        _recentlyPlayedIds.where((id) => id != song.id).toList();
    _queueSongIds = _queueSongIds.where((id) => id != song.id).toList();
    _playlists = _playlists
        .map(
          (playlist) => playlist.copyWith(
            songIds: playlist.songIds.where((id) => id != song.id).toList(),
          ),
        )
        .toList();
    if (_currentSong?.id == song.id) {
      _stopSimulation();
      _loadedAudioSongId = null;
      try {
        await _audioPlayer?.stop();
      } catch (_) {}
      _currentSong = _songs.isNotEmpty ? _songs.first : null;
      _isPlaying = false;
      _position = Duration.zero;
      _duration = _currentSong?.duration ?? Duration.zero;
    }
    await _persistLocalPaths();
    notifyListeners();
  }

  Future<void> _persistLocalPaths() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localPaths = _songs
          .where((s) => s.isLocalFile && s.path != null)
          .map((s) => s.path!)
          .toList(growable: false);
      await prefs.setStringList(_prefsLocalPathsKey, localPaths);
    } catch (_) {}
  }

  // Settings updates
  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsGaplessKey, next.gaplessPlayback);
      await prefs.setBool(_prefsResumeKey, next.resumePlayback);
      await prefs.setBool(_prefsCrossfadeKey, next.crossfade);
      await prefs.setString(_prefsThemeKey, next.themeOption.name);
      await prefs.setString(_prefsEqPresetKey, next.equalizerPreset);
      await prefs.setString(_prefsListenerNameKey, next.listenerName);
    } catch (_) {}
  }

  Future<void> setListenerName(String name) async {
    await updateSettings(_settings.copyWith(listenerName: name.trim()));
  }

  void selectEqualizerPreset(String presetName) {
    unawaited(updateSettings(applyEqualizerPreset(_settings, presetName)));
  }

  void setEqualizerBand(int index, double value) {
    unawaited(
      updateSettings(
        updateEqualizerBandValue(_settings, bandIndex: index, value: value),
      ),
    );
  }

  void addMusicFolder(String folderPath) {
    final next = addIndexedFolderPath(_settings, folderPath);
    if (next.indexedFolders.length != _settings.indexedFolders.length) {
      unawaited(updateSettings(next));
    }
  }

  // Permission operations
  Future<AudioAccessStatus> checkAudioPermission() async {
    _audioAccessStatus = await _permissionService.checkAudioAccess();
    notifyListeners();
    return _audioAccessStatus;
  }

  Future<AudioAccessStatus> requestAudioPermission() async {
    _audioAccessStatus = await _permissionService.requestAudioAccess();
    notifyListeners();
    return _audioAccessStatus;
  }

  Future<bool> openAudioPermissionSettings() {
    return _permissionService.openSystemSettings();
  }

  @override
  void dispose() {
    _stopSimulation();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playerStateSub?.cancel();
    _audioPlayer?.dispose();
    super.dispose();
  }
}

class MusicScope extends InheritedNotifier<MusicController> {
  const MusicScope({
    super.key,
    required MusicController controller,
    required super.child,
  }) : super(notifier: controller);

  static MusicController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MusicScope>();
    assert(scope != null, 'MusicScope not found in widget tree');
    return scope!.notifier!;
  }
}

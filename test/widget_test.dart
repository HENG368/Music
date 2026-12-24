import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:listen_your_self/main.dart';
import 'package:listen_your_self/model/playlist.dart';
import 'package:listen_your_self/model/song.dart';
import 'package:listen_your_self/service/audio_permission_service.dart';
import 'package:listen_your_self/service/music_controller.dart';
import 'package:listen_your_self/theme/app_theme.dart';

class _GrantingPermissionService implements AudioPermissionService {
  @override
  Future<AudioAccessStatus> checkAudioAccess() async =>
      AudioAccessStatus.granted;

  @override
  Future<AudioAccessStatus> requestAudioAccess() async =>
      AudioAccessStatus.granted;

  @override
  Future<bool> openSystemSettings() async => true;
}

const _testSongs = [
  Song(
    id: 'yesterday',
    title: 'Yesterday',
    artist: 'The Beatles',
    genre: 'Rock',
    duration: Duration(minutes: 2, seconds: 5),
    artColor: Color(0xFF8E7F52),
  ),
  Song(
    id: 'midnight_city',
    title: 'Midnight City',
    artist: 'M83',
    genre: 'Pop',
    duration: Duration(minutes: 3, seconds: 45),
    artColor: Color(0xFF7C54A8),
  ),
  Song(
    id: 'sunset_lover',
    title: 'Sunset Lover',
    artist: 'Petit Biscuit',
    genre: 'Chill',
    duration: Duration(minutes: 3, seconds: 57),
    artColor: Color(0xFFC07A56),
  ),
  Song(
    id: 'weightless',
    title: 'Weightless',
    artist: 'Marconi Union',
    genre: 'Chill',
    duration: Duration(minutes: 8, seconds: 9),
    artColor: Color(0xFF467E87),
  ),
];

void main() {
  group('Welcome page & empty library state', () {
    testWidgets(
      'navigates welcome flow and displays No songs available when library is empty',
      (WidgetTester tester) async {
        final controller = MusicController(
          loadPersisted: false,
          permissionService: _GrantingPermissionService(),
          initialSongs: const [],
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(MyApp(controller: controller));
        await tester.pumpAndSettle();

        expect(find.text('Welcome to Music App'), findsOneWidget);
        expect(find.text('1 / 4'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Organize & Find Instantly'), findsOneWidget);
        expect(find.text('2 / 4'), findsOneWidget);

        // Go back one sub-page and verify Back button works
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
        expect(find.text('1 / 4'), findsOneWidget);

        // Advance to page 4
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();
        }
        expect(find.text('Tuned to Your Vibe'), findsOneWidget);
        expect(find.text('Get Started'), findsOneWidget);

        // Enter listener name and select Midnight theme
        await tester.enterText(find.byType(TextField), 'Vanna');
        await tester.tap(find.text('Midnight'));
        await tester.pumpAndSettle();
        expect(controller.settings.themeOption, AppThemeOption.midnight);

        await tester.tap(find.text('Get Started'));
        await tester.pumpAndSettle();

        // Permission page appears right after Welcome
        expect(find.text('Access Your Audio Library'), findsOneWidget);
        await tester.tap(find.text('Allow Audio Access'));
        await tester.pumpAndSettle();

        // Home starts with no default songs and shows the empty message
        expect(find.text('Music App'), findsOneWidget);
        expect(find.textContaining('Vanna'), findsOneWidget);
        expect(find.text('No songs available'), findsOneWidget);
        expect(find.text('Import Music'), findsOneWidget);
        expect(find.text('Yesterday'), findsNothing);

        // Library tab also shows empty state
        await tester.tap(find.text('Library'));
        await tester.pumpAndSettle();
        expect(find.text('My Library'), findsOneWidget);
        expect(find.text('No songs available'), findsOneWidget);
        expect(find.text('Import Music'), findsOneWidget);

        // Search screen also shows empty state when no songs are loaded
        await tester.tap(find.byTooltip('Full search'));
        await tester.pumpAndSettle();
        expect(find.text('No songs available'), findsOneWidget);
      },
    );

    testWidgets(
      'loads bundled default songs on Home, Library, and MiniPlayer',
      (WidgetTester tester) async {
        final controller = MusicController(
          loadPersisted: false,
          permissionService: _GrantingPermissionService(),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(MyApp(controller: controller));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Not now'));
        await tester.pumpAndSettle();

        expect(find.text('Your songs'), findsOneWidget);
        expect(find.text('Harleys In Hawaii'), findsAtLeastNWidgets(1));
        expect(find.text('I Will Survive'), findsOneWidget);
        expect(find.text('No songs available'), findsNothing);

        await tester.tap(find.text('Library'));
        await tester.pumpAndSettle();
        expect(find.text('My Library'), findsOneWidget);
        expect(find.text('Katy Perry'), findsAtLeastNWidgets(1));
        expect(find.text('Demi Lovato'), findsOneWidget);
        expect(find.text('The Weeknd'), findsOneWidget);
      },
    );
  });

  group('Core Music App screens', () {
    testWidgets('Library filters, Search matches & empty state, and Playlists work',
        (WidgetTester tester) async {
      final controller = MusicController(
        loadPersisted: false,
        initialSongs: _testSongs,
        initialPlaylists: const [
          Playlist(
            id: 'study_focus',
            name: 'Study Focus',
            artColor: Color(0xFF557594),
            songIds: ['weightless', 'sunset_lover'],
          ),
        ],
        initialCurrentSongId: 'midnight_city',
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(MyApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      // Library tab & genre chip filter
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('My Library'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);

      await tester.tap(find.text('Chill'));
      await tester.pumpAndSettle();
      expect(find.text('Sunset Lover'), findsOneWidget);
      expect(find.text('Yesterday'), findsNothing);

      // Dedicated Search screen: matching and no-results states
      await tester.tap(find.byTooltip('Full search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bea');
      await tester.pumpAndSettle();
      expect(find.textContaining('MATCHING SONGS'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzzqqq');
      await tester.pumpAndSettle();
      expect(find.text('No results found'), findsOneWidget);
      expect(find.text('Try another song title or artist.'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Playlists tab: create playlist and open Study Focus detail
      await tester.tap(find.text('Playlists'));
      await tester.pumpAndSettle();
      expect(find.text('Your collections'), findsOneWidget);
      expect(find.text('Study Focus'), findsOneWidget);

      await tester.tap(find.byTooltip('Create playlist'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Evening Jazz');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Evening Jazz'), findsOneWidget);

      await tester.tap(find.text('Study Focus'));
      await tester.pumpAndSettle();
      expect(find.text('Play All'), findsOneWidget);
      expect(find.text('Add Songs'), findsOneWidget);
      expect(find.text('Weightless'), findsOneWidget);
    });

    testWidgets('Player, Equalizer sheet, Queue, and Settings interactions work',
        (WidgetTester tester) async {
      final controller = MusicController(
        loadPersisted: false,
        initialSongs: _testSongs,
        initialCurrentSongId: 'midnight_city',
        initialQueueSongIds: const ['weightless', 'sunset_lover'],
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(MyApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      // Open Now Playing screen from Mini Player
      await tester.tap(find.text('Midnight City').last);
      await tester.pumpAndSettle();
      expect(find.text('Add to Playlist'), findsOneWidget);

      // Open Equalizer sheet and switch preset
      await tester.tap(find.byTooltip('Equalizer'));
      await tester.pumpAndSettle();
      expect(find.text('Bass Boost'), findsOneWidget);
      await tester.tap(find.text('Bass Boost'));
      await tester.pumpAndSettle();
      expect(controller.settings.equalizerPreset, 'Bass Boost');
      Navigator.of(tester.element(find.text('Equalizer'))).pop();
      await tester.pumpAndSettle();

      // Open Queue screen
      await tester.tap(find.byTooltip('Open queue'));
      await tester.pumpAndSettle();
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('NOW PLAYING'), findsOneWidget);
      expect(find.text('Up next'), findsOneWidget);
      expect(find.text('Add songs to queue'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Open Settings screen, toggle Crossfade, and scroll to About Music
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Gapless playback'), findsOneWidget);

      await tester.tap(find.byType(Switch).at(2));
      await tester.pumpAndSettle();
      expect(controller.settings.crossfade, isTrue);

      await tester.scrollUntilVisible(
        find.text('About Music'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Music folders'), findsOneWidget);
      expect(find.text('About Music'), findsOneWidget);
    });
  });
}

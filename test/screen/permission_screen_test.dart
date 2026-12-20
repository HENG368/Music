import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:listen_your_self/screen/welcome/permission_screen.dart';
import 'package:listen_your_self/service/audio_permission_service.dart';
import 'package:listen_your_self/service/music_controller.dart';
import 'package:listen_your_self/theme/app_theme.dart';

class FakeAudioPermissionService implements AudioPermissionService {
  FakeAudioPermissionService({
    this.nextStatus = AudioAccessStatus.granted,
  });

  AudioAccessStatus nextStatus;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<AudioAccessStatus> checkAudioAccess() async => nextStatus;

  @override
  Future<AudioAccessStatus> requestAudioAccess() async {
    requestCalls += 1;
    return nextStatus;
  }

  @override
  Future<bool> openSystemSettings() async {
    openSettingsCalls += 1;
    return true;
  }
}

Widget _wrapPermissionScreen(MusicController controller) {
  return MusicScope(
    controller: controller,
    child: MaterialApp(
      theme: AppTheme.build(AppThemeOption.dark),
      home: const PermissionScreen(),
    ),
  );
}

void main() {
  group('PermissionScreen', () {
    testWidgets('enters Home automatically when audio permission is granted',
        (WidgetTester tester) async {
      final fakeService = FakeAudioPermissionService(
        nextStatus: AudioAccessStatus.granted,
      );
      final controller = MusicController(
        loadPersisted: false,
        permissionService: fakeService,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrapPermissionScreen(controller));
      await tester.pumpAndSettle();

      expect(find.text('Access Your Audio Library'), findsOneWidget);
      expect(find.text('Allow Audio Access'), findsOneWidget);

      await tester.tap(find.text('Allow Audio Access'));
      await tester.pumpAndSettle();

      expect(fakeService.requestCalls, 1);
      expect(controller.audioAccessStatus, AudioAccessStatus.granted);
      expect(find.text('Music App'), findsOneWidget);
    });

    testWidgets('shows feedback when denied and allows opening settings when permanently denied',
        (WidgetTester tester) async {
      final fakeService = FakeAudioPermissionService(
        nextStatus: AudioAccessStatus.denied,
      );
      final controller = MusicController(
        loadPersisted: false,
        permissionService: fakeService,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrapPermissionScreen(controller));
      await tester.pumpAndSettle();

      // First attempt: denied
      await tester.tap(find.text('Allow Audio Access'));
      await tester.pumpAndSettle();

      expect(find.text('Permission denied'), findsOneWidget);
      expect(find.textContaining('Audio access was denied'), findsOneWidget);

      // Second attempt: permanently denied -> CTA changes to Open App Settings
      fakeService.nextStatus = AudioAccessStatus.permanentlyDenied;
      await tester.tap(find.text('Allow Audio Access'));
      await tester.pumpAndSettle();

      expect(find.text('Blocked in system settings'), findsOneWidget);
      expect(find.text('Open App Settings'), findsOneWidget);

      await tester.tap(find.text('Open App Settings'));
      await tester.pumpAndSettle();
      expect(fakeService.openSettingsCalls, 1);
    });

    testWidgets('can continue to Home without granting permission',
        (WidgetTester tester) async {
      final fakeService = FakeAudioPermissionService(
        nextStatus: AudioAccessStatus.denied,
      );
      final controller = MusicController(
        loadPersisted: false,
        permissionService: fakeService,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrapPermissionScreen(controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue without permission'));
      await tester.pumpAndSettle();

      expect(fakeService.requestCalls, 0);
      expect(find.text('Music App'), findsOneWidget);
    });
  });
}

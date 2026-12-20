import 'package:flutter_test/flutter_test.dart';
import 'package:listen_your_self/features/permission_functions.dart';

void main() {
  group('resolveAudioAccessStatus', () {
    test('returns granted when either audio or storage is granted', () {
      expect(
        resolveAudioAccessStatus(audioGranted: true, storageGranted: false),
        AudioAccessStatus.granted,
      );
      expect(
        resolveAudioAccessStatus(audioGranted: false, storageGranted: true),
        AudioAccessStatus.granted,
      );
    });

    test('returns permanentlyDenied, restricted, or denied when not granted', () {
      expect(
        resolveAudioAccessStatus(
          audioGranted: false,
          storageGranted: false,
          permanentlyDenied: true,
        ),
        AudioAccessStatus.permanentlyDenied,
      );
      expect(
        resolveAudioAccessStatus(
          audioGranted: false,
          storageGranted: false,
          restricted: true,
        ),
        AudioAccessStatus.restricted,
      );
      expect(
        resolveAudioAccessStatus(audioGranted: false, storageGranted: false),
        AudioAccessStatus.denied,
      );
    });
  });

  group('permission labels and feedback', () {
    test('checks granted helper accurately', () {
      expect(isAudioAccessGranted(AudioAccessStatus.granted), isTrue);
      expect(isAudioAccessGranted(AudioAccessStatus.denied), isFalse);
      expect(isAudioAccessGranted(AudioAccessStatus.unknown), isFalse);
    });

    test('returns clear status and action labels for every state', () {
      expect(permissionStatusLabel(AudioAccessStatus.unknown), 'Not requested yet');
      expect(permissionStatusLabel(AudioAccessStatus.granted), 'Access granted');
      expect(permissionStatusLabel(AudioAccessStatus.denied), 'Permission denied');
      expect(
        permissionStatusLabel(AudioAccessStatus.permanentlyDenied),
        'Blocked in system settings',
      );

      expect(
        permissionActionLabel(AudioAccessStatus.unknown),
        'Allow Audio Access',
      );
      expect(
        permissionActionLabel(AudioAccessStatus.granted),
        'Continue to Music App',
      );
      expect(
        permissionActionLabel(AudioAccessStatus.permanentlyDenied),
        'Open App Settings',
      );
    });

    test('provides feedback message only for non-granted error states', () {
      expect(permissionFeedbackMessage(AudioAccessStatus.unknown), isNull);
      expect(permissionFeedbackMessage(AudioAccessStatus.granted), isNull);
      expect(permissionFeedbackMessage(AudioAccessStatus.denied), isNotNull);
      expect(
        permissionFeedbackMessage(AudioAccessStatus.permanentlyDenied),
        contains('Open App Settings'),
      );
      expect(
        permissionFeedbackMessage(AudioAccessStatus.restricted),
        contains('restricted'),
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:listen_your_self/features/format_functions.dart';

void main() {
  group('formatDuration', () {
    test('pads minutes and seconds with leading zeros', () {
      expect(formatDuration(Duration.zero), '00:00');
      expect(
        formatDuration(const Duration(minutes: 1, seconds: 5)),
        '01:05',
      );
      expect(
        formatDuration(const Duration(minutes: 12, seconds: 45)),
        '12:45',
      );
    });

    test('clamps negative durations to 00:00', () {
      expect(formatDuration(const Duration(seconds: -10)), '00:00');
    });
  });

  group('formatCompactDuration', () {
    test('does not zero-pad single-digit minutes', () {
      expect(
        formatCompactDuration(const Duration(minutes: 8, seconds: 9)),
        '8:09',
      );
      expect(
        formatCompactDuration(const Duration(minutes: 0, seconds: 42)),
        '0:42',
      );
    });

    test('clamps negative durations to 0:00', () {
      expect(formatCompactDuration(const Duration(seconds: -3)), '0:00');
    });
  });

  group('greeting helpers', () {
    test('returns morning, afternoon, or evening based on hour', () {
      expect(greetingForHour(6), 'Good morning');
      expect(greetingForHour(11), 'Good morning');
      expect(greetingForHour(12), 'Good afternoon');
      expect(greetingForHour(17), 'Good afternoon');
      expect(greetingForHour(18), 'Good evening');
      expect(greetingForHour(23), 'Good evening');
    });

    test('formats personalized greeting when listener name is provided', () {
      final afternoon = DateTime(2026, 12, 20, 14, 0);
      expect(
        formatPersonalizedGreeting('  Alex  ', afternoon),
        'Good afternoon, Alex',
      );
      expect(formatPersonalizedGreeting('   ', afternoon), 'Good afternoon');
    });
  });

  group('extractSongTitleFromPath', () {
    test('strips directory path and file extension', () {
      expect(
        extractSongTitleFromPath('/storage/Music/Midnight City.mp3'),
        'Midnight City',
      );
      expect(
        extractSongTitleFromPath(r'C:\Users\Music\Sunset.Lover.m4a'),
        'Sunset.Lover',
      );
    });

    test('handles filenames without extensions or empty paths', () {
      expect(extractSongTitleFromPath('ambient_track'), 'ambient_track');
      expect(extractSongTitleFromPath('/'), 'Untitled Track');
    });
  });
}

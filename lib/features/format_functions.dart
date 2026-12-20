// Formatting, greeting, and path-parsing helper functions.

String formatDuration(Duration duration) {
  final safeDuration = duration.isNegative ? Duration.zero : duration;
  final minutes = safeDuration.inMinutes.toString().padLeft(2, '0');
  final seconds =
      safeDuration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String formatCompactDuration(Duration duration) {
  final safeDuration = duration.isNegative ? Duration.zero : duration;
  final minutes = safeDuration.inMinutes;
  final seconds =
      safeDuration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String greetingForHour(int hour) {
  final normalizedHour = hour % 24;
  if (normalizedHour < 12) {
    return 'Good morning';
  }
  if (normalizedHour < 18) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

String timeOfDayGreeting([DateTime? now]) {
  return greetingForHour((now ?? DateTime.now()).hour);
}

String formatPersonalizedGreeting(String listenerName, [DateTime? now]) {
  final greeting = timeOfDayGreeting(now);
  final trimmed = listenerName.trim();
  if (trimmed.isEmpty) {
    return greeting;
  }
  return '$greeting, $trimmed';
}

String extractSongTitleFromPath(String path) {
  final fileName = path.split(RegExp(r'[/\\]')).last.trim();
  if (fileName.isEmpty) {
    return 'Untitled Track';
  }
  final dotIndex = fileName.lastIndexOf('.');
  return dotIndex > 0 ? fileName.substring(0, dotIndex) : fileName;
}

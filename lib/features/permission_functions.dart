// Pure helper functions for resolving and describing audio storage permissions.

enum AudioAccessStatus {
  unknown,
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

AudioAccessStatus resolveAudioAccessStatus({
  required bool audioGranted,
  required bool storageGranted,
  bool permanentlyDenied = false,
  bool restricted = false,
}) {
  if (audioGranted || storageGranted) {
    return AudioAccessStatus.granted;
  }
  if (permanentlyDenied) {
    return AudioAccessStatus.permanentlyDenied;
  }
  if (restricted) {
    return AudioAccessStatus.restricted;
  }
  return AudioAccessStatus.denied;
}

bool isAudioAccessGranted(AudioAccessStatus status) {
  return status == AudioAccessStatus.granted;
}

String permissionStatusLabel(AudioAccessStatus status) {
  switch (status) {
    case AudioAccessStatus.unknown:
      return 'Not requested yet';
    case AudioAccessStatus.granted:
      return 'Access granted';
    case AudioAccessStatus.denied:
      return 'Permission denied';
    case AudioAccessStatus.permanentlyDenied:
      return 'Blocked in system settings';
    case AudioAccessStatus.restricted:
      return 'Restricted by device';
  }
}

String permissionActionLabel(AudioAccessStatus status) {
  switch (status) {
    case AudioAccessStatus.granted:
      return 'Continue to Music App';
    case AudioAccessStatus.permanentlyDenied:
      return 'Open App Settings';
    case AudioAccessStatus.unknown:
    case AudioAccessStatus.denied:
    case AudioAccessStatus.restricted:
      return 'Allow Audio Access';
  }
}

String? permissionFeedbackMessage(AudioAccessStatus status) {
  switch (status) {
    case AudioAccessStatus.denied:
      return 'Audio access was denied. Tap "Allow Audio Access" to try again, or continue with built-in tracks.';
    case AudioAccessStatus.permanentlyDenied:
      return 'Audio access is blocked. Open App Settings to enable audio permission, or continue without it.';
    case AudioAccessStatus.restricted:
      return 'Audio access is restricted on this device. You can still continue with offline sample tracks.';
    case AudioAccessStatus.unknown:
    case AudioAccessStatus.granted:
      return null;
  }
}

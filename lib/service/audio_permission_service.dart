import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../features/permission_functions.dart';

abstract class AudioPermissionService {
  Future<AudioAccessStatus> checkAudioAccess();
  Future<AudioAccessStatus> requestAudioAccess();
  Future<bool> openSystemSettings();
}

class DeviceAudioPermissionService implements AudioPermissionService {
  const DeviceAudioPermissionService();

  bool get _supportsRuntimePermission {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Future<AudioAccessStatus> checkAudioAccess() async {
    if (!_supportsRuntimePermission) {
      return AudioAccessStatus.granted;
    }
    try {
      final audioStatus = await Permission.audio.status;
      if (audioStatus.isGranted) {
        return AudioAccessStatus.granted;
      }
      final storageStatus = await Permission.storage.status;
      return resolveAudioAccessStatus(
        audioGranted: audioStatus.isGranted,
        storageGranted: storageStatus.isGranted,
        permanentlyDenied:
            audioStatus.isPermanentlyDenied && storageStatus.isPermanentlyDenied,
        restricted: audioStatus.isRestricted || storageStatus.isRestricted,
      );
    } on MissingPluginException {
      return AudioAccessStatus.granted;
    } on PlatformException {
      return AudioAccessStatus.denied;
    }
  }

  @override
  Future<AudioAccessStatus> requestAudioAccess() async {
    if (!_supportsRuntimePermission) {
      return AudioAccessStatus.granted;
    }
    try {
      final audioStatus = await Permission.audio.request();
      if (audioStatus.isGranted) {
        return AudioAccessStatus.granted;
      }
      final storageStatus = await Permission.storage.request();
      return resolveAudioAccessStatus(
        audioGranted: audioStatus.isGranted,
        storageGranted: storageStatus.isGranted,
        permanentlyDenied:
            audioStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied,
        restricted: audioStatus.isRestricted || storageStatus.isRestricted,
      );
    } on MissingPluginException {
      return AudioAccessStatus.granted;
    } on PlatformException {
      return AudioAccessStatus.denied;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    if (!_supportsRuntimePermission) {
      return false;
    }
    try {
      return await openAppSettings();
    } on MissingPluginException {
      return false;
    }
  }
}

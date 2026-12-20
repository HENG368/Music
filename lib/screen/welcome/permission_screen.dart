import 'package:flutter/material.dart';

import '../../features/permission_functions.dart';
import '../../service/music_controller.dart';
import '../../theme/app_theme.dart';
import '../app_shell.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key, this.isFromSettings = false});

  final bool isFromSettings;

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _isRequesting = false;

  void _enterApp() {
    if (widget.isFromSettings) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => const AppShell(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _handlePrimaryAction(MusicController controller) async {
    final currentStatus = controller.audioAccessStatus;

    if (isAudioAccessGranted(currentStatus)) {
      _enterApp();
      return;
    }

    if (currentStatus == AudioAccessStatus.permanentlyDenied) {
      await controller.openAudioPermissionSettings();
      return;
    }

    setState(() => _isRequesting = true);
    final result = await controller.requestAudioPermission();
    if (!mounted) {
      return;
    }
    setState(() => _isRequesting = false);

    if (isAudioAccessGranted(result) && !widget.isFromSettings) {
      _enterApp();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = MusicScope.of(context);
    final colors = context.appColors;
    final status = controller.audioAccessStatus;
    final feedback = permissionFeedbackMessage(status);
    final granted = isAudioAccessGranted(status);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.accentStrong.withValues(alpha: 0.16),
              colors.background,
              colors.background,
            ],
            stops: const [0.0, 0.36, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    if (widget.isFromSettings)
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.chevron_left_rounded,
                          color: colors.textPrimary,
                          size: 28,
                        ),
                        tooltip: 'Back',
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border),
                        ),
                        child: Text(
                          'Permission',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const Spacer(),
                    if (!widget.isFromSettings)
                      TextButton(
                        onPressed: _enterApp,
                        child: Text(
                          'Not now',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: granted
                              ? const Color(0xFF1F3A2F)
                              : colors.accentSoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: granted
                                ? const Color(0xFF4ADE80).withValues(alpha: 0.5)
                                : colors.accent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              granted
                                  ? Icons.check_circle_rounded
                                  : Icons.verified_user_outlined,
                              size: 15,
                              color: granted
                                  ? const Color(0xFF4ADE80)
                                  : colors.accent,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              permissionStatusLabel(status),
                              style: TextStyle(
                                color: granted
                                    ? const Color(0xFF4ADE80)
                                    : colors.accent,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: 132,
                        height: 132,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(34),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF4A257A), Color(0xFF9B5CFF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colors.accentStrong.withValues(alpha: 0.35),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          granted
                              ? Icons.library_music_rounded
                              : Icons.audio_file_rounded,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        'Access Your Audio Library',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Allow Music App to read local audio files on your device so you can import and play your songs offline.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          children: [
                            _PermissionInfoRow(
                              icon: Icons.folder_open_rounded,
                              title: 'Local Audio Files',
                              subtitle:
                                  'Play MP3, M4A, WAV, and FLAC saved on your device.',
                              colors: colors,
                            ),
                            const SizedBox(height: 14),
                            _PermissionInfoRow(
                              icon: Icons.lock_outline_rounded,
                              title: '100% Private & Offline',
                              subtitle:
                                  'Your files never leave your device and no account is needed.',
                              colors: colors,
                            ),
                            const SizedBox(height: 14),
                            _PermissionInfoRow(
                              icon: Icons.tune_rounded,
                              title: 'Always Under Your Control',
                              subtitle:
                                  'You can grant or revoke audio access anytime in Settings.',
                              colors: colors,
                            ),
                          ],
                        ),
                      ),
                      if (feedback != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colors.liked.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: colors.liked,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  feedback,
                                  style: TextStyle(
                                    color: colors.textSecondary,
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colors.accentStrong, colors.accent],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ElevatedButton(
                          onPressed: _isRequesting
                              ? null
                              : () => _handlePrimaryAction(controller),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: const Color(0xFF0D0B14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isRequesting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Color(0xFF0D0B14),
                                  ),
                                )
                              : Text(
                                  permissionActionLabel(status),
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    if (!widget.isFromSettings && !granted) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: TextButton(
                          onPressed: _enterApp,
                          child: Text(
                            'Continue without permission',
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionInfoRow extends StatelessWidget {
  const _PermissionInfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.accentSoft,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 19, color: colors.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

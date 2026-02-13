import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/gradient_background.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../live/presentation/providers/live_session_provider.dart';
import '../../../live/presentation/widgets/video_panel.dart';
import '../providers/rooms_provider.dart';

class GoLiveScreen extends StatefulWidget {
  const GoLiveScreen({super.key});

  @override
  State<GoLiveScreen> createState() => _GoLiveScreenState();
}

class _GoLiveScreenState extends State<GoLiveScreen> {
  bool _busy = false;

  Future<bool> _ensurePublishPermissions() async {
    final Map<Permission, PermissionStatus> result = await <Permission>[
      Permission.camera,
      Permission.microphone,
    ].request();

    final bool cameraGranted = result[Permission.camera]?.isGranted ?? false;
    final bool micGranted = result[Permission.microphone]?.isGranted ?? false;
    if (cameraGranted && micGranted) {
      return true;
    }

    if (!mounted) {
      return false;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Camera and microphone permissions are required to go live.',
        ),
      ),
    );
    return false;
  }

  Future<void> _startLive() async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final RoomsProvider roomsProvider = context.read<RoomsProvider>();
    final LiveSessionProvider liveProvider = context
        .read<LiveSessionProvider>();

    final user = authProvider.user;
    if (user == null) {
      return;
    }

    final bool hasPermissions = await _ensurePublishPermissions();
    if (!hasPermissions) {
      return;
    }

    setState(() => _busy = true);
    try {
      final String idToken = await authProvider.getIdToken();

      final room = await roomsProvider.startOrReuseHostRoom(
        hostUid: user.uid,
        hostName: user.email,
      );
      if (room != null) {
        await liveProvider.startHostSession(
          room: room,
          uid: user.uid,
          idToken: idToken,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _endLive() async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final RoomsProvider roomsProvider = context.read<RoomsProvider>();
    final LiveSessionProvider liveProvider = context
        .read<LiveSessionProvider>();

    final user = authProvider.user;
    final room = liveProvider.currentRoom;
    if (user == null || room == null) {
      return;
    }

    setState(() => _busy = true);
    try {
      await liveProvider.disconnect();
      await roomsProvider.endHostRoom(roomId: room.roomId, hostUid: user.uid);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Go Live')),
      body: GradientBackground(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer2<RoomsProvider, LiveSessionProvider>(
            builder:
                (
                  BuildContext context,
                  RoomsProvider roomsProvider,
                  LiveSessionProvider liveProvider,
                  Widget? child,
                ) {
                  final bool isHostingActive =
                      liveProvider.isConnected && liveProvider.isHost;
                  final bool showBusy = _busy || liveProvider.isConnecting;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(
                                isHostingActive
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: isHostingActive
                                    ? Colors.red
                                    : Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isHostingActive
                                    ? 'You are LIVE'
                                    : 'Ready to go live',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      VideoPanel(
                        track: liveProvider.localVideoTrack,
                        emptyMessage:
                            'Local preview will appear when live starts.',
                      ),
                      const SizedBox(height: 16),
                      if (roomsProvider.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            roomsProvider.errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      if (liveProvider.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            liveProvider.errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: showBusy
                            ? null
                            : isHostingActive
                            ? _endLive
                            : _startLive,
                        child: showBusy
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(isHostingActive ? 'End Live' : 'Start Live'),
                      ),
                    ],
                  );
                },
          ),
        ),
      ),
    );
  }
}

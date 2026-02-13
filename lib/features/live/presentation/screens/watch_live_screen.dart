import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/gradient_background.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../rooms/domain/entities/room.dart';
import '../providers/live_session_provider.dart';
import '../widgets/video_panel.dart';

class WatchLiveScreen extends StatefulWidget {
  const WatchLiveScreen({super.key, required this.room});

  final Room room;

  @override
  State<WatchLiveScreen> createState() => _WatchLiveScreenState();
}

class _WatchLiveScreenState extends State<WatchLiveScreen> {
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _joinAsViewer();
    });
  }

  @override
  void dispose() {
    context.read<LiveSessionProvider>().disconnect();
    super.dispose();
  }

  Future<void> _joinAsViewer() async {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final LiveSessionProvider liveProvider = context
        .read<LiveSessionProvider>();
    final user = authProvider.user;
    if (user == null) {
      return;
    }

    setState(() => _isJoining = true);
    try {
      final String idToken = await authProvider.getIdToken();
      await liveProvider.startViewerSession(
        room: widget.room,
        uid: user.uid,
        idToken: idToken,
      );
    } finally {
      if (mounted) {
        setState(() => _isJoining = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Watching ${widget.room.hostName}')),
      body: GradientBackground(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<LiveSessionProvider>(
            builder:
                (
                  BuildContext context,
                  LiveSessionProvider liveProvider,
                  Widget? child,
                ) {
                  if (_isJoining || liveProvider.isConnecting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (liveProvider.errorMessage != null) {
                    return Center(child: Text(liveProvider.errorMessage!));
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'Host: ${widget.room.hostName}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      VideoPanel(
                        track: liveProvider.hostRemoteVideoTrack(
                          widget.room.hostUid,
                        ),
                        emptyMessage: 'Waiting for host video...',
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: () async {
                          await liveProvider.disconnect();
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text('Leave'),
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

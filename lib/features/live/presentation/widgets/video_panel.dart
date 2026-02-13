import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

class VideoPanel extends StatelessWidget {
  const VideoPanel({
    super.key,
    required this.track,
    required this.emptyMessage,
  });

  final lk.VideoTrack? track;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: <Color>[Color(0xFF0E7A6A), Color(0xFFE86E4A)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(14),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: track == null
                ? Center(
                    child: Text(
                      emptyMessage,
                      style: const TextStyle(color: Colors.white),
                    ),
                  )
                : lk.VideoTrackRenderer(track!),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import '../../../../core/error/app_exception.dart';
import '../../../rooms/domain/entities/room.dart';
import '../../domain/entities/live_token.dart';
import '../../domain/usecases/fetch_live_token_use_case.dart';

class LiveSessionProvider extends ChangeNotifier {
  LiveSessionProvider({required FetchLiveTokenUseCase fetchLiveTokenUseCase})
    : _fetchLiveTokenUseCase = fetchLiveTokenUseCase;

  final FetchLiveTokenUseCase _fetchLiveTokenUseCase;

  lk.Room? _activeRoom;
  Room? _currentRoom;
  LiveRole? _sessionRole;
  bool _isConnecting = false;
  String? _errorMessage;

  lk.Room? get activeRoom => _activeRoom;
  Room? get currentRoom => _currentRoom;
  LiveRole? get sessionRole => _sessionRole;
  bool get isConnecting => _isConnecting;
  bool get isConnected => _activeRoom != null;
  bool get isHost => _sessionRole == LiveRole.host;
  String? get errorMessage => _errorMessage;

  lk.VideoTrack? get localVideoTrack {
    final lk.LocalParticipant? participant = _activeRoom?.localParticipant;
    if (participant == null) {
      return null;
    }
    for (final publication in participant.videoTrackPublications) {
      final lk.Track? track = publication.track;
      if (track is lk.VideoTrack) {
        return track;
      }
    }
    return null;
  }

  lk.VideoTrack? hostRemoteVideoTrack(String hostUid) {
    final lk.Room? room = _activeRoom;
    if (room == null) {
      return null;
    }

    lk.RemoteParticipant? hostParticipant;
    for (final participant in room.remoteParticipants.values) {
      if (participant.identity == hostUid) {
        hostParticipant = participant;
        break;
      }
    }
    if (hostParticipant == null) {
      return null;
    }

    for (final publication in hostParticipant.videoTrackPublications) {
      final lk.Track? track = publication.track;
      if (track is lk.VideoTrack) {
        return track;
      }
    }
    return null;
  }

  Future<void> startHostSession({
    required Room room,
    required String uid,
    required String idToken,
  }) {
    return _startSession(
      room: room,
      uid: uid,
      idToken: idToken,
      role: LiveRole.host,
    );
  }

  Future<void> startViewerSession({
    required Room room,
    required String uid,
    required String idToken,
  }) {
    return _startSession(
      room: room,
      uid: uid,
      idToken: idToken,
      role: LiveRole.viewer,
    );
  }

  Future<void> _startSession({
    required Room room,
    required String uid,
    required String idToken,
    required LiveRole role,
  }) async {
    _isConnecting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await disconnect(notify: false);

      final LiveToken token = await _fetchLiveTokenUseCase(
        uid: uid,
        roomName: room.livekitRoomName,
        role: role,
        idToken: idToken,
      );

      final lk.Room sessionRoom = lk.Room();
      await sessionRoom.connect(token.livekitUrl, token.token);
      sessionRoom.addListener(_onRoomChanged);

      if (role == LiveRole.host) {
        await sessionRoom.localParticipant?.setCameraEnabled(true);
        await sessionRoom.localParticipant?.setMicrophoneEnabled(true);
      }

      _activeRoom = sessionRoom;
      _currentRoom = room;
      _sessionRole = role;
      _errorMessage = null;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to connect to live session.';
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  Future<void> disconnect({bool notify = true}) async {
    final lk.Room? room = _activeRoom;
    if (room != null) {
      room.removeListener(_onRoomChanged);
      try {
        await room.disconnect();
      } catch (_) {
        // Keep cleanup flow resilient even if LiveKit disconnect throws.
      }
    }

    _activeRoom = null;
    _currentRoom = null;
    _sessionRole = null;
    _isConnecting = false;
    if (notify) {
      notifyListeners();
    }
  }

  void _onRoomChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect(notify: false);
    super.dispose();
  }
}

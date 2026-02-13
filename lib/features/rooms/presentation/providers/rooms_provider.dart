import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/room.dart';
import '../../domain/usecases/end_live_room_use_case.dart';
import '../../domain/usecases/start_live_room_use_case.dart';
import '../../domain/usecases/watch_live_rooms_use_case.dart';

class RoomsProvider extends ChangeNotifier {
  RoomsProvider({
    required WatchLiveRoomsUseCase watchLiveRoomsUseCase,
    required StartLiveRoomUseCase startLiveRoomUseCase,
    required EndLiveRoomUseCase endLiveRoomUseCase,
  }) : _watchLiveRoomsUseCase = watchLiveRoomsUseCase,
       _startLiveRoomUseCase = startLiveRoomUseCase,
       _endLiveRoomUseCase = endLiveRoomUseCase;

  final WatchLiveRoomsUseCase _watchLiveRoomsUseCase;
  final StartLiveRoomUseCase _startLiveRoomUseCase;
  final EndLiveRoomUseCase _endLiveRoomUseCase;

  StreamSubscription<List<Room>>? _subscription;

  bool _isLoading = false;
  String? _errorMessage;
  List<Room> _liveRooms = <Room>[];
  Room? _hostActiveRoom;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Room> get liveRooms => _liveRooms;
  Room? get hostActiveRoom => _hostActiveRoom;

  void startObservingLiveRooms() {
    if (_subscription != null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _watchLiveRoomsUseCase().listen(
      (List<Room> rooms) {
        _liveRooms = rooms;
        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<Room?> startOrReuseHostRoom({
    required String hostUid,
    required String hostName,
  }) async {
    _errorMessage = null;
    notifyListeners();
    try {
      final Room room = await _startLiveRoomUseCase(
        hostUid: hostUid,
        hostName: hostName,
      );
      _hostActiveRoom = room;
      notifyListeners();
      return room;
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    } catch (_) {
      _errorMessage = 'Unexpected error while starting live room.';
      notifyListeners();
      return null;
    }
  }

  Future<void> endHostRoom({
    required String roomId,
    required String hostUid,
  }) async {
    _errorMessage = null;
    notifyListeners();
    try {
      await _endLiveRoomUseCase(roomId: roomId, hostUid: hostUid);
      _hostActiveRoom = null;
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    } catch (_) {
      _errorMessage = 'Unexpected error while ending live room.';
      notifyListeners();
    }
  }

  void clearHostRoom() {
    _hostActiveRoom = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:solo_live_streaming/features/rooms/domain/entities/room.dart';
import 'package:solo_live_streaming/features/rooms/domain/repositories/rooms_repository.dart';
import 'package:solo_live_streaming/features/rooms/domain/usecases/end_live_room_use_case.dart';
import 'package:solo_live_streaming/features/rooms/domain/usecases/start_live_room_use_case.dart';
import 'package:solo_live_streaming/features/rooms/domain/usecases/watch_live_rooms_use_case.dart';
import 'package:solo_live_streaming/features/rooms/presentation/providers/rooms_provider.dart';

class FakeRoomsRepository implements RoomsRepository {
  final StreamController<List<Room>> _streamController =
      StreamController<List<Room>>.broadcast();

  final List<Room> _rooms = <Room>[];

  @override
  Stream<List<Room>> watchLiveRooms() => _streamController.stream;

  @override
  Future<Room> createOrReuseLiveRoom({
    required String hostUid,
    required String hostName,
  }) async {
    final Room existing =
        _rooms
            .where((Room r) => r.hostUid == hostUid && r.isLive)
            .firstOrNull ??
        Room(
          roomId: 'room-${_rooms.length + 1}',
          hostUid: hostUid,
          hostName: hostName,
          status: RoomStatus.live,
          livekitRoomName: 'room_live_${_rooms.length + 1}',
          createdAt: DateTime.now(),
        );

    if (!_rooms.contains(existing)) {
      _rooms.add(existing);
      _streamController.add(
        List<Room>.from(_rooms.where((Room r) => r.isLive)),
      );
    }

    return existing;
  }

  @override
  Future<void> endLiveRoom({
    required String roomId,
    required String hostUid,
  }) async {
    final int index = _rooms.indexWhere((Room r) => r.roomId == roomId);
    if (index < 0) {
      return;
    }
    final Room room = _rooms[index];
    _rooms[index] = Room(
      roomId: room.roomId,
      hostUid: room.hostUid,
      hostName: room.hostName,
      status: RoomStatus.ended,
      livekitRoomName: room.livekitRoomName,
      createdAt: room.createdAt,
    );
    _streamController.add(List<Room>.from(_rooms.where((Room r) => r.isLive)));
  }

  void dispose() {
    _streamController.close();
  }
}

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => this.isEmpty ? null : first;
}

void main() {
  group('RoomsProvider', () {
    late FakeRoomsRepository repository;
    late RoomsProvider provider;

    setUp(() {
      repository = FakeRoomsRepository();
      provider = RoomsProvider(
        watchLiveRoomsUseCase: WatchLiveRoomsUseCase(repository),
        startLiveRoomUseCase: StartLiveRoomUseCase(repository),
        endLiveRoomUseCase: EndLiveRoomUseCase(repository),
      );
    });

    tearDown(() {
      repository.dispose();
      provider.dispose();
    });

    test('startOrReuseHostRoom sets host active room', () async {
      final Room? room = await provider.startOrReuseHostRoom(
        hostUid: 'host-1',
        hostName: 'host@example.com',
      );
      expect(room, isNotNull);
      expect(provider.hostActiveRoom?.hostUid, 'host-1');
    });
  });
}

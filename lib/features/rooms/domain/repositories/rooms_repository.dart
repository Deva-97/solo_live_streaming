import '../entities/room.dart';

abstract class RoomsRepository {
  Stream<List<Room>> watchLiveRooms();

  Future<Room> createOrReuseLiveRoom({
    required String hostUid,
    required String hostName,
  });

  Future<void> endLiveRoom({required String roomId, required String hostUid});
}

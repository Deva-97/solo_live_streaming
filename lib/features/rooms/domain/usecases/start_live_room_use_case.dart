import '../entities/room.dart';
import '../repositories/rooms_repository.dart';

class StartLiveRoomUseCase {
  StartLiveRoomUseCase(this._repository);

  final RoomsRepository _repository;

  Future<Room> call({required String hostUid, required String hostName}) {
    return _repository.createOrReuseLiveRoom(
      hostUid: hostUid,
      hostName: hostName,
    );
  }
}

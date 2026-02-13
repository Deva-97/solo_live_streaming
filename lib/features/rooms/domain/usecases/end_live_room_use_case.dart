import '../repositories/rooms_repository.dart';

class EndLiveRoomUseCase {
  EndLiveRoomUseCase(this._repository);

  final RoomsRepository _repository;

  Future<void> call({required String roomId, required String hostUid}) {
    return _repository.endLiveRoom(roomId: roomId, hostUid: hostUid);
  }
}

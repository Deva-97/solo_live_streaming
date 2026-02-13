import '../entities/room.dart';
import '../repositories/rooms_repository.dart';

class WatchLiveRoomsUseCase {
  WatchLiveRoomsUseCase(this._repository);

  final RoomsRepository _repository;

  Stream<List<Room>> call() {
    return _repository.watchLiveRooms();
  }
}

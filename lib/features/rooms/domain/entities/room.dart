enum RoomStatus { live, ended }

class Room {
  const Room({
    required this.roomId,
    required this.hostUid,
    required this.hostName,
    required this.status,
    required this.livekitRoomName,
    required this.createdAt,
  });

  final String roomId;
  final String hostUid;
  final String hostName;
  final RoomStatus status;
  final String livekitRoomName;
  final DateTime createdAt;

  bool get isLive => status == RoomStatus.live;
}

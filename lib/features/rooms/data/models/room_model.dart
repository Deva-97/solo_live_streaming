import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/room.dart';

class RoomModel extends Room {
  const RoomModel({
    required super.roomId,
    required super.hostUid,
    required super.hostName,
    required super.status,
    required super.livekitRoomName,
    required super.createdAt,
  });

  factory RoomModel.fromFirestoreDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final Timestamp? createdAtTs = data['createdAt'] as Timestamp?;

    return RoomModel(
      roomId: (data['roomId'] ?? doc.id).toString(),
      hostUid: (data['hostUid'] ?? '').toString(),
      hostName: (data['hostName'] ?? '').toString(),
      status: (data['status'] ?? 'ended') == 'live'
          ? RoomStatus.live
          : RoomStatus.ended,
      livekitRoomName: (data['livekitRoomName'] ?? '').toString(),
      createdAt:
          createdAtTs?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/room.dart';
import '../../domain/repositories/rooms_repository.dart';
import '../models/room_model.dart';

class RoomsRepositoryImpl implements RoomsRepository {
  RoomsRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection('rooms');

  @override
  Stream<List<Room>> watchLiveRooms() {
    return _rooms.where('status', isEqualTo: 'live').snapshots().map((
      QuerySnapshot<Map<String, dynamic>> snapshot,
    ) {
      final List<RoomModel> rooms = snapshot.docs
          .map(RoomModel.fromFirestoreDoc)
          .toList();
      rooms.sort((Room a, Room b) => b.createdAt.compareTo(a.createdAt));
      return rooms;
    });
  }

  @override
  Future<Room> createOrReuseLiveRoom({
    required String hostUid,
    required String hostName,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> existing = await _rooms
        .where('hostUid', isEqualTo: hostUid)
        .where('status', isEqualTo: 'live')
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      return RoomModel.fromFirestoreDoc(existing.docs.first);
    }

    final DocumentReference<Map<String, dynamic>> doc = _rooms.doc();
    final String roomId = doc.id;
    final String livekitRoomName = 'room_$roomId';

    await doc.set(<String, dynamic>{
      'roomId': roomId,
      'hostUid': hostUid,
      'hostName': hostName,
      'status': 'live',
      'createdAt': FieldValue.serverTimestamp(),
      'livekitRoomName': livekitRoomName,
    });

    final DocumentSnapshot<Map<String, dynamic>> created = await doc.get();
    if (!created.exists) {
      throw const AppException('Unable to create room document.');
    }

    return RoomModel.fromFirestoreDoc(created);
  }

  @override
  Future<void> endLiveRoom({
    required String roomId,
    required String hostUid,
  }) async {
    final DocumentReference<Map<String, dynamic>> doc = _rooms.doc(roomId);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await doc.get();
    if (!snapshot.exists) {
      throw const AppException('Room not found.');
    }

    final String roomHostUid = (snapshot.data()?['hostUid'] ?? '').toString();
    if (roomHostUid != hostUid) {
      throw const AppException('Only room host can end this live session.');
    }

    await doc.update(<String, dynamic>{'status': 'ended'});
  }
}

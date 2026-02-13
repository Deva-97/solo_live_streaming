import '../../domain/entities/live_token.dart';

class LiveTokenModel extends LiveToken {
  const LiveTokenModel({
    required super.token,
    required super.roomName,
    required super.participantIdentity,
    required super.role,
    required super.livekitUrl,
  });

  factory LiveTokenModel.fromJson(Map<String, dynamic> json) {
    final String roleRaw = (json['role'] ?? 'viewer').toString();
    return LiveTokenModel(
      token: (json['token'] ?? '').toString(),
      roomName: (json['roomName'] ?? '').toString(),
      participantIdentity: (json['participantIdentity'] ?? '').toString(),
      role: roleRaw == 'host' ? LiveRole.host : LiveRole.viewer,
      livekitUrl: (json['livekitUrl'] ?? '').toString(),
    );
  }
}

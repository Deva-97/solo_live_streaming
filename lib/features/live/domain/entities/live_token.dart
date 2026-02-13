enum LiveRole { host, viewer }

class LiveToken {
  const LiveToken({
    required this.token,
    required this.roomName,
    required this.participantIdentity,
    required this.role,
    required this.livekitUrl,
  });

  final String token;
  final String roomName;
  final String participantIdentity;
  final LiveRole role;
  final String livekitUrl;
}

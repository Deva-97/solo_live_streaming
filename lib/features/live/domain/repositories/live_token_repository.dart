import '../entities/live_token.dart';

abstract class LiveTokenRepository {
  Future<LiveToken> fetchToken({
    required String uid,
    required String roomName,
    required LiveRole role,
    required String idToken,
  });
}

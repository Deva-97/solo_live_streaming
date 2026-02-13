import '../entities/live_token.dart';
import '../repositories/live_token_repository.dart';

class FetchLiveTokenUseCase {
  FetchLiveTokenUseCase(this._repository);

  final LiveTokenRepository _repository;

  Future<LiveToken> call({
    required String uid,
    required String roomName,
    required LiveRole role,
    required String idToken,
  }) {
    return _repository.fetchToken(
      uid: uid,
      roomName: roomName,
      role: role,
      idToken: idToken,
    );
  }
}

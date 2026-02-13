import '../../../../core/config/env.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/live_token.dart';
import '../../domain/repositories/live_token_repository.dart';
import '../models/live_token_model.dart';

class LiveTokenRepositoryImpl implements LiveTokenRepository {
  LiveTokenRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<LiveToken> fetchToken({
    required String uid,
    required String roomName,
    required LiveRole role,
    required String idToken,
  }) async {
    final Map<String, dynamic> response = await _apiClient.get(
      path: '/token',
      headers: <String, String>{'Authorization': 'Bearer $idToken'},
      queryParameters: <String, String>{
        'uid': uid,
        'room': roomName,
        'role': role.name,
      },
    );

    final LiveTokenModel token = LiveTokenModel.fromJson(response);
    if (token.token.isEmpty) {
      throw const AppException('Token API returned an empty token.');
    }

    final String resolvedUrl = token.livekitUrl.isNotEmpty
        ? token.livekitUrl
        : Env.livekitUrl;
    if (resolvedUrl.isEmpty) {
      throw const AppException(
        'LiveKit URL missing in API response and LIVEKIT_URL is not configured.',
      );
    }

    return LiveTokenModel(
      token: token.token,
      roomName: token.roomName.isNotEmpty ? token.roomName : roomName,
      participantIdentity: token.participantIdentity.isNotEmpty
          ? token.participantIdentity
          : uid,
      role: role,
      livekitUrl: resolvedUrl,
    );
  }
}

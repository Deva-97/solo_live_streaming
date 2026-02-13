import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_id_token_use_case.dart';
import '../../features/auth/domain/usecases/login_use_case.dart';
import '../../features/auth/domain/usecases/logout_use_case.dart';
import '../../features/auth/domain/usecases/register_use_case.dart';
import '../../features/auth/domain/usecases/watch_auth_state_use_case.dart';
import '../../features/live/data/repositories/live_token_repository_impl.dart';
import '../../features/live/domain/repositories/live_token_repository.dart';
import '../../features/live/domain/usecases/fetch_live_token_use_case.dart';
import '../../features/rooms/data/repositories/rooms_repository_impl.dart';
import '../../features/rooms/domain/repositories/rooms_repository.dart';
import '../../features/rooms/domain/usecases/end_live_room_use_case.dart';
import '../../features/rooms/domain/usecases/start_live_room_use_case.dart';
import '../../features/rooms/domain/usecases/watch_live_rooms_use_case.dart';
import '../config/env.dart';
import '../network/api_client.dart';

class ServiceLocator {
  static late final FirebaseAuth firebaseAuth;
  static late final FirebaseFirestore firestore;
  static late final http.Client httpClient;
  static late final ApiClient apiClient;

  static late final AuthRepository authRepository;
  static late final RoomsRepository roomsRepository;
  static late final LiveTokenRepository liveTokenRepository;

  static late final LoginUseCase loginUseCase;
  static late final RegisterUseCase registerUseCase;
  static late final LogoutUseCase logoutUseCase;
  static late final WatchAuthStateUseCase watchAuthStateUseCase;
  static late final GetIdTokenUseCase getIdTokenUseCase;

  static late final WatchLiveRoomsUseCase watchLiveRoomsUseCase;
  static late final StartLiveRoomUseCase startLiveRoomUseCase;
  static late final EndLiveRoomUseCase endLiveRoomUseCase;

  static late final FetchLiveTokenUseCase fetchLiveTokenUseCase;

  static void init() {
    firebaseAuth = FirebaseAuth.instance;
    firestore = FirebaseFirestore.instance;
    httpClient = http.Client();

    apiClient = ApiClient(httpClient: httpClient, baseUrl: Env.tokenApiBaseUrl);

    authRepository = AuthRepositoryImpl(firebaseAuth);
    roomsRepository = RoomsRepositoryImpl(firestore);
    liveTokenRepository = LiveTokenRepositoryImpl(apiClient);

    loginUseCase = LoginUseCase(authRepository);
    registerUseCase = RegisterUseCase(authRepository);
    logoutUseCase = LogoutUseCase(authRepository);
    watchAuthStateUseCase = WatchAuthStateUseCase(authRepository);
    getIdTokenUseCase = GetIdTokenUseCase(authRepository);

    watchLiveRoomsUseCase = WatchLiveRoomsUseCase(roomsRepository);
    startLiveRoomUseCase = StartLiveRoomUseCase(roomsRepository);
    endLiveRoomUseCase = EndLiveRoomUseCase(roomsRepository);

    fetchLiveTokenUseCase = FetchLiveTokenUseCase(liveTokenRepository);
  }
}

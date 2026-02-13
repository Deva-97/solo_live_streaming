import '../repositories/auth_repository.dart';

class GetIdTokenUseCase {
  GetIdTokenUseCase(this._repository);

  final AuthRepository _repository;

  Future<String> call() {
    return _repository.getIdToken();
  }
}

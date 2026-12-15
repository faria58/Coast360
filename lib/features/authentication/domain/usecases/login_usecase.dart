import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/resources/failure.dart';
import '../../../../core/resources/usecase.dart';
import '../entities/officer.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  const LoginParams({required this.userId, required this.password});

  final String userId;
  final String password;
}

@lazySingleton
class LoginUsecase
    implements Usecase<Future<Either<Failure, Officer>>, LoginParams> {
  const LoginUsecase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Officer>> call(LoginParams params) =>
      _repository.login(userId: params.userId, password: params.password);
}

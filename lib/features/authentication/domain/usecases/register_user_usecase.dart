import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUserUseCase implements UseCase<User, RegisterUserParams> {
  final AuthRepository repository;

  RegisterUserUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(RegisterUserParams params) async {
    return await repository.registerWithEmail(
      email: params.email,
      password: params.password,
      name: params.name,
      username: params.username,
    );
  }
}

// Parámetros
class RegisterUserParams extends Equatable {
  final String email;
  final String password;
  final String name;
  final String username;

  const RegisterUserParams({
    required this.email,
    required this.password,
    required this.name,
    required this.username,
  });

  @override
  List<Object?> get props => [email, password, name, username];
}

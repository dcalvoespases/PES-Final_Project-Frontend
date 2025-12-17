import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:peskaos_front/core/error/failures.dart';
import 'package:peskaos_front/features/authentication/domain/entities/user.dart';
import 'package:peskaos_front/features/authentication/domain/repositories/auth_repository.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/login_with_email_usecase.dart';

// ✅ Este import se genera automáticamente después de ejecutar build_runner
import 'login_with_email_usecase_test.mocks.dart';

@GenerateMocks([AuthRepository])
void main() {
  late LoginWithEmailUseCase usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = LoginWithEmailUseCase(mockAuthRepository);
  });

  const tEmail = 'test@example.com';
  const tPassword = 'password123';
  const tUser = User(
    uid: '123',
    email: tEmail,
    name: 'Test User',
    username: 'testuser',
    role: 'user',
    points: 0,
    streak: 0,
  );

  test('should login user with email and password', () async {
    // arrange
    when(mockAuthRepository.loginWithEmail(
      email: anyNamed('email'),
      password: anyNamed('password'),
    )).thenAnswer((_) async => const Right(tUser));

    // act
    final result = await usecase(const LoginWithEmailParams(
      email: tEmail,
      password: tPassword,
    ));

    // assert
    expect(result, const Right(tUser));
    verify(mockAuthRepository.loginWithEmail(
      email: tEmail,
      password: tPassword,
    ));
    verifyNoMoreInteractions(mockAuthRepository);
  });

  test('should return failure when repository fails', () async {
    // arrange
    const tFailure = 'Authentication failed';
    when(mockAuthRepository.loginWithEmail(
      email: anyNamed('email'),
      password: anyNamed('password'),
    )).thenAnswer((_) async => const Left(
      AuthenticationFailure(tFailure),
    ));

    // act
    final result = await usecase(const LoginWithEmailParams(
      email: tEmail,
      password: tPassword,
    ));

    // assert
    expect(result, const Left(AuthenticationFailure(tFailure)));
    verify(mockAuthRepository.loginWithEmail(
      email: tEmail,
      password: tPassword,
    ));
    verifyNoMoreInteractions(mockAuthRepository);
  });
}

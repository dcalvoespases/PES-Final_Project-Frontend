import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:peskaos_front/core/error/failures.dart';
import 'package:peskaos_front/features/authentication/domain/entities/user.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/login_with_email_usecase.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/login_with_google_usecase.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/register_user_usecase.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/send_password_reset_usecase.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/get_current_user_usecase.dart';
import 'package:peskaos_front/features/authentication/domain/usecases/check_auth_status_usecase.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_event.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_state.dart';

// ✅ Este import se genera automáticamente después de ejecutar build_runner
import 'auth_bloc_test.mocks.dart';

// ✅ GENERAR MOCKS PARA TODOS LOS USE CASES
@GenerateMocks([
  LoginWithEmailUseCase,
  LoginWithGoogleUseCase,
  RegisterUserUseCase,
  LogoutUseCase,
  SendPasswordResetUseCase,
  GetCurrentUserUseCase,
  CheckAuthStatusUseCase,
])
void main() {
  late AuthBloc authBloc;
  late MockLoginWithEmailUseCase mockLoginWithEmail;
  late MockLoginWithGoogleUseCase mockLoginWithGoogle;
  late MockRegisterUserUseCase mockRegisterUser;
  late MockLogoutUseCase mockLogout;
  late MockSendPasswordResetUseCase mockSendPasswordReset;
  late MockGetCurrentUserUseCase mockGetCurrentUser;
  late MockCheckAuthStatusUseCase mockCheckAuthStatus;

  setUp(() {
    mockLoginWithEmail = MockLoginWithEmailUseCase();
    mockLoginWithGoogle = MockLoginWithGoogleUseCase();
    mockRegisterUser = MockRegisterUserUseCase();
    mockLogout = MockLogoutUseCase();
    mockSendPasswordReset = MockSendPasswordResetUseCase();
    mockGetCurrentUser = MockGetCurrentUserUseCase();
    mockCheckAuthStatus = MockCheckAuthStatusUseCase();

    authBloc = AuthBloc(
      loginWithEmail: mockLoginWithEmail,
      loginWithGoogle: mockLoginWithGoogle,
      registerUser: mockRegisterUser,
      logout: mockLogout,
      sendPasswordReset: mockSendPasswordReset,
      getCurrentUser: mockGetCurrentUser,
      checkAuthStatus: mockCheckAuthStatus,
    );
  });

  tearDown(() {
    authBloc.close();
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

  group('LoginWithEmailRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when login is successful',
      build: () {
        // ✅ CORREGIDO: El use case se llama como función, no como método
        when(mockLoginWithEmail.call(
          email: anyNamed('email'),
          password: anyNamed('password'),
        )).thenAnswer((_) async => const Right(tUser));
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginWithEmailRequested(
        email: tEmail,
        password: tPassword,
      )),
      expect: () => [
        const AuthLoading(),
        const Authenticated(tUser),
      ],
      verify: (_) {
        verify(mockLoginWithEmail.call(
          email: tEmail,
          password: tPassword,
        ));
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when login fails',
      build: () {
        when(mockLoginWithEmail.call(
          email: anyNamed('email'),
          password: anyNamed('password'),
        )).thenAnswer(
          (_) async => const Left(AuthenticationFailure('Invalid credentials')),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginWithEmailRequested(
        email: tEmail,
        password: tPassword,
      )),
      expect: () => [
        const AuthLoading(),
        const AuthError('Invalid credentials'),
      ],
    );
  });

  group('LoginWithGoogleRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when Google login is successful',
      build: () {
        when(mockLoginWithGoogle.call()).thenAnswer(
          (_) async => const Right(tUser),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginWithGoogleRequested()),
      expect: () => [
        const AuthLoading(),
        const Authenticated(tUser),
      ],
      verify: (_) {
        verify(mockLoginWithGoogle.call());
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when Google login fails',
      build: () {
        when(mockLoginWithGoogle.call()).thenAnswer(
          (_) async => const Left(
            AuthenticationFailure('Google sign-in cancelled'),
          ),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginWithGoogleRequested()),
      expect: () => [
        const AuthLoading(),
        const AuthError('Google sign-in cancelled'),
      ],
    );
  });

  group('RegisterRequested', () {
    const tName = 'Test User';
    const tUsername = 'testuser';

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when registration is successful',
      build: () {
        when(mockRegisterUser.call(
          email: anyNamed('email'),
          password: anyNamed('password'),
          name: anyNamed('name'),
          username: anyNamed('username'),
        )).thenAnswer((_) async => const Right(tUser));
        return authBloc;
      },
      act: (bloc) => bloc.add(const RegisterRequested(
        email: tEmail,
        password: tPassword,
        name: tName,
        username: tUsername,
      )),
      expect: () => [
        const AuthLoading(),
        const Authenticated(tUser),
      ],
      verify: (_) {
        verify(mockRegisterUser.call(
          email: tEmail,
          password: tPassword,
          name: tName,
          username: tUsername,
        ));
      },
    );
  });

  group('LogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Unauthenticated] when logout is successful',
      build: () {
        when(mockLogout.call()).thenAnswer(
          (_) async => const Right(null),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const LogoutRequested()),
      expect: () => [
        const AuthLoading(),
        const Unauthenticated(),
      ],
      verify: (_) {
        verify(mockLogout.call());
      },
    );
  });

  group('PasswordResetRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [PasswordResetLoading, PasswordResetEmailSent] when reset is successful',
      build: () {
        when(mockSendPasswordReset.call(any)).thenAnswer(
          (_) async => const Right(null),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const PasswordResetRequested(tEmail)),
      expect: () => [
        const PasswordResetLoading(),
        const PasswordResetEmailSent(),
      ],
      verify: (_) {
        verify(mockSendPasswordReset.call(tEmail));
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [PasswordResetLoading, AuthError] when reset fails',
      build: () {
        when(mockSendPasswordReset.call(any)).thenAnswer(
          (_) async => const Left(
            AuthenticationFailure('Email not found'),
          ),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const PasswordResetRequested(tEmail)),
      expect: () => [
        const PasswordResetLoading(),
        const AuthError('Email not found'),
      ],
    );
  });

  group('CheckAuthStatusRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when user is authenticated',
      build: () {
        when(mockGetCurrentUser.call()).thenAnswer(
          (_) async => const Right(tUser),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const CheckAuthStatusRequested()),
      expect: () => [
        const AuthLoading(),
        const Authenticated(tUser),
      ],
      verify: (_) {
        verify(mockGetCurrentUser.call());
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Unauthenticated] when user is not authenticated',
      build: () {
        when(mockGetCurrentUser.call()).thenAnswer(
          (_) async => const Right(null),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(const CheckAuthStatusRequested()),
      expect: () => [
        const AuthLoading(),
        const Unauthenticated(),
      ],
      verify: (_) {
        verify(mockGetCurrentUser.call());
      },
    );
  });
}

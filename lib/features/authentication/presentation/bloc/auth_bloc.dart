import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_with_email_usecase.dart';
import '../../domain/usecases/login_with_google_usecase.dart';
import '../../domain/usecases/register_user_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/send_password_reset_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/check_auth_status_usecase.dart';
import '../../domain/usecases/delete_account_usecase.dart';
import '../../../../core/usecases/usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginWithEmailUseCase loginWithEmail;
  final LoginWithGoogleUseCase loginWithGoogle;
  final RegisterUserUseCase registerUser;
  final LogoutUseCase logout;
  final SendPasswordResetUseCase sendPasswordReset;
  final GetCurrentUserUseCase getCurrentUser;
  final CheckAuthStatusUseCase checkAuthStatus;
  final DeleteAccountUsecase deleteAccount;

  AuthBloc({
    required this.loginWithEmail,
    required this.loginWithGoogle,
    required this.registerUser,
    required this.logout,
    required this.sendPasswordReset,
    required this.getCurrentUser,
    required this.checkAuthStatus,
    required this.deleteAccount,
  }) : super(const AuthInitial()) {
    on<LoginWithEmailRequested>(_onLoginWithEmail);
    on<LoginWithGoogleRequested>(_onLoginWithGoogle);
    on<RegisterRequested>(_onRegister);
    on<LogoutRequested>(_onLogout);
    on<PasswordResetRequested>(_onPasswordReset);
    on<CheckAuthStatusRequested>(_onCheckAuthStatus);
    on<AuthErrorDismissed>(_onAuthErrorDismissed);
    on<ContinueWithoutLoginRequested>(_onContinueWithoutLoginRequested);
    on<DeletionRequested>(_onDeletion);
  }

  Future<void> _onLoginWithEmail(
    LoginWithEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await loginWithEmail(
      LoginWithEmailParams(
        email: event.email,
        password: event.password,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLoginWithGoogle(
    LoginWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await loginWithGoogle(NoParams());

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onRegister(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await registerUser(
      RegisterUserParams(
        email: event.email,
        password: event.password,
        name: event.name,
        username: event.username,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLogout(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await logout(NoParams());

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const Unauthenticated()),
    );
  }

  Future<void> _onPasswordReset(
    PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const PasswordResetLoading());

    final result = await sendPasswordReset(
      SendPasswordResetParams(email: event.email),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const PasswordResetEmailSent()),
    );
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await getCurrentUser(NoParams());

    result.fold(
      (failure) => emit(const Unauthenticated()),
      (user) {
        if (user != null) {
          emit(Authenticated(user));
        } else {
          emit(const Unauthenticated());
        }
      },
    );
  }

  Future<void> _onAuthErrorDismissed(
    AuthErrorDismissed event,
    Emitter<AuthState> emit,
  ) async {
    emit(const Unauthenticated());
  }

  Future<void> _onContinueWithoutLoginRequested(
    ContinueWithoutLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    // User chose to continue without logging in. Emit Unauthenticated so
    // UI can react (profile will show login/register message).
    emit(const Unauthenticated());
  }

  Future<void> _onDeletion(
    DeletionRequested event,
    Emitter<AuthState> emit,
    ) async {
      emit(const AuthLoading());

      final result = await deleteAccount(NoParams());

      result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const Unauthenticated()),
    );
    }
}

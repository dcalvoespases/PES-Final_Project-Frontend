import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../session_manager.dart';
import '../../data/datasources/auth_local_data_source.dart';
import '../../domain/usecases/check_auth_status_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_with_email_usecase.dart';
import '../../domain/usecases/login_with_google_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_user_usecase.dart';
import '../../domain/usecases/send_password_reset_usecase.dart';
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
  final AuthLocalDataSource authLocalDataSource;

  AuthBloc({
    required this.loginWithEmail,
    required this.loginWithGoogle,
    required this.registerUser,
    required this.logout,
    required this.sendPasswordReset,
    required this.getCurrentUser,
    required this.checkAuthStatus,
    required this.authLocalDataSource,
  }) : super(const AuthInitial()) {
    on<LoginWithEmailRequested>(_onLoginWithEmail);
    on<LoginWithGoogleRequested>(_onLoginWithGoogle);
    on<RegisterRequested>(_onRegister);
    on<LogoutRequested>(_onLogout);
    on<PasswordResetRequested>(_onPasswordReset);
    on<CheckAuthStatusRequested>(_onCheckAuthStatus);
    on<AuthErrorDismissed>(_onAuthErrorDismissed);
    on<ContinueWithoutLoginRequested>(_onContinueWithoutLoginRequested);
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

    await result.fold(
      (failure) async => emit(AuthError(failure.message)),
      (user) async {
        // Sincronizar token con SessionManager para compatibilidad
        await _syncTokenToSessionManager();
        emit(Authenticated(user));
      },
    );
  }

  Future<void> _onLoginWithGoogle(
    LoginWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await loginWithGoogle(NoParams());

    await result.fold(
      (failure) async => emit(AuthError(failure.message)),
      (user) async {
        // Sincronizar token con SessionManager para compatibilidad
        await _syncTokenToSessionManager();
        // Si es un cliente recién registrado con Google, marcar como nuevo
        final isClient = user.role?.toLowerCase() == 'client';
        emit(Authenticated(user, isNewRegistration: isClient));
      },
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

    await result.fold(
      (failure) async => emit(AuthError(failure.message)),
      (user) async {
        // Sincronizar token con SessionManager para compatibilidad
        await _syncTokenToSessionManager();
        // Si es un cliente, marcar como registro nuevo para completar perfil
        final isClient = user.role?.toLowerCase() == 'client';
        emit(Authenticated(user, isNewRegistration: isClient));
      },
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

    await result.fold(
      (failure) async => emit(const Unauthenticated()),
      (user) async {
        if (user != null) {
          // Sincronizar token con SessionManager para compatibilidad
          await _syncTokenToSessionManager();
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

  /// Sincroniza el token del AuthLocalDataSource con SessionManager
  Future<void> _syncTokenToSessionManager() async {
    try {
      print('🔵 [AuthBloc] Iniciando sincronización de token...');
      final tokenModel = await authLocalDataSource.getCachedToken();
      if (tokenModel != null) {
        print('   Token encontrado en AuthLocalDataSource: ${tokenModel.token.substring(0, 30)}...');
        await SessionManager.saveToken(tokenModel.token);
        print('✅ Token sincronizado con SessionManager');
        
        // Verificar que se guardó correctamente
        final verifyToken = await SessionManager.getToken();
        if (verifyToken != null) {
          print('✅ Verificación: Token recuperado correctamente de SessionManager');
        } else {
          print('❌ Verificación: No se pudo recuperar el token de SessionManager');
        }
      } else {
        print('⚠️ No hay token en AuthLocalDataSource para sincronizar');
      }
    } catch (e) {
      print('⚠️ Error sincronizando token con SessionManager: $e');
    }
  }
}

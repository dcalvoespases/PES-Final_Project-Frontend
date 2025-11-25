import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Authentication
import '../../features/authentication/data/datasources/auth_local_data_source.dart';
import '../../features/authentication/data/datasources/auth_remote_data_source.dart';
import '../../features/authentication/data/datasources/backend_data_source.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/login_with_email_usecase.dart';
import '../../features/authentication/domain/usecases/login_with_google_usecase.dart';
import '../../features/authentication/domain/usecases/register_user_usecase.dart';
import '../../features/authentication/domain/usecases/logout_usecase.dart';
import '../../features/authentication/domain/usecases/send_password_reset_usecase.dart';
import '../../features/authentication/domain/usecases/get_current_user_usecase.dart';
import '../../features/authentication/domain/usecases/check_auth_status_usecase.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';

// EcoTrader imports
import '../../features/eco_trader/data/datasources/traders_local_data_source.dart';
import '../../features/eco_trader/data/repositories/traders_repository_impl.dart';
import '../../features/eco_trader/domain/repositories/traders_repository.dart';
import '../../features/eco_trader/domain/usecases/get_traders_usecase.dart';
import '../../features/eco_trader/domain/usecases/search_traders_usecase.dart';
import '../../features/eco_trader/presentation/bloc/traders_bloc.dart';

// Profile Feature (NUEVO)
import '../../features/profile/data/datasources/profile_local_data_source.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile.dart';
import '../../features/profile/domain/usecases/update_language.dart';
import '../../features/profile/domain/usecases/update_profile.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ============================================================================
  // AUTHENTICATION FEATURE
  // ============================================================================

  // -------------------- BLoC --------------------
  sl.registerFactory(
    () => AuthBloc(
      loginWithEmail: sl(),
      loginWithGoogle: sl(),
      registerUser: sl(),
      logout: sl(),
      sendPasswordReset: sl(),
      getCurrentUser: sl(),
      checkAuthStatus: sl(),
    ),
  );

  // -------------------- Use Cases --------------------
  sl.registerLazySingleton(() => LoginWithEmailUseCase(sl()));
  sl.registerLazySingleton(() => LoginWithGoogleUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => SendPasswordResetUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => CheckAuthStatusUseCase(sl()));

  // -------------------- Repository --------------------
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      backendDataSource: sl(),
    ),
  );

  // -------------------- Data Sources --------------------
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl(),
      googleSignIn: sl(),
    ),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      secureStorage: sl(),
    ),
  );

  sl.registerLazySingleton<BackendDataSource>(
    () => BackendDataSourceImpl(
      client: sl(),
    ),
  );

  // ============================================================================
  // EXTERNAL DEPENDENCIES
  // ============================================================================

  // -------------------- Firebase --------------------
  sl.registerLazySingleton(() => FirebaseAuth.instance);

  // -------------------- Google Sign In --------------------
  sl.registerLazySingleton(
    () => GoogleSignIn(
      scopes: [
        'email',
        'profile',
      ],
    ),
  );

  // -------------------- HTTP Client --------------------
  if (!sl.isRegistered<http.Client>()) {
    sl.registerLazySingleton(() => http.Client());
  }

  // -------------------- Secure Storage --------------------
  if (!sl.isRegistered<FlutterSecureStorage>()) {
    sl.registerLazySingleton(
      () => const FlutterSecureStorage(
        aOptions: AndroidOptions(
          encryptedSharedPreferences: true,
        ),
      ),
    );
  }

  //! Features - EcoTrader
  
  // Bloc - CRÍTICO: Debe estar registrado
  sl.registerFactory(
    () => TradersBloc(
      getTradersUseCase: sl(),
      searchTradersUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetTradersUseCase(sl()));
  sl.registerLazySingleton(() => SearchTradersUseCase(sl()));

  // Repository
  sl.registerLazySingleton<TradersRepository>(
    () => TradersRepositoryImpl(localDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<TradersLocalDataSource>(
    () => TradersLocalDataSourceImpl(),
  );

  //! Core
  
  // External
  sl.registerLazySingleton(() => Dio());

  // BLoC
  sl.registerFactory(
    () => ProfileBloc(
      getProfile: sl(),
      updateProfile: sl(),
      updateLanguage: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetProfile(sl()));
  sl.registerLazySingleton(() => UpdateProfile(sl()));
  sl.registerLazySingleton(() => UpdateLanguage(sl()));

  // Repository
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // Data Sources
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      client: sl(),
      authLocalDataSource: sl(),
      baseUrl: sl<String>(instanceName: 'baseUrl'),
    ),
  );

  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(sharedPreferences: sl()),
  );
}

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_config.dart';
import '../network/network_info.dart';

// Authentication
import '../../features/authentication/data/datasources/auth_local_data_source.dart';
import '../../features/authentication/data/datasources/auth_remote_data_source.dart';
import '../../features/authentication/data/datasources/backend_data_source.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/check_auth_status_usecase.dart';
import '../../features/authentication/domain/usecases/get_current_user_usecase.dart';
import '../../features/authentication/domain/usecases/login_with_email_usecase.dart';
import '../../features/authentication/domain/usecases/login_with_google_usecase.dart';
import '../../features/authentication/domain/usecases/logout_usecase.dart';
import '../../features/authentication/domain/usecases/register_user_usecase.dart';
import '../../features/authentication/domain/usecases/send_password_reset_usecase.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/eco_scanner/data/datasources/detect_remote_data_source.dart';
// EcoScanner Feature
import '../../features/eco_scanner/data/datasources/scanner_local_data_source.dart';
import '../../features/eco_scanner/data/datasources/scanner_remote_data_source.dart';
import '../../features/eco_scanner/data/repositories/detect_repository_impl.dart';
import '../../features/eco_scanner/data/repositories/scanner_repository_impl.dart';
import '../../features/eco_scanner/domain/repositories/detect_repository.dart';
import '../../features/eco_scanner/domain/repositories/scanner_repository.dart';
import '../../features/eco_scanner/domain/usecases/detect_waste.dart';
import '../../features/eco_scanner/domain/usecases/get_product_info_usecase.dart';
import '../../features/eco_scanner/domain/usecases/scan_barcode_usecase.dart';
import '../../features/eco_scanner/presentation/bloc/detect_bloc.dart';
import '../../features/eco_scanner/presentation/bloc/scanner_bloc.dart';
// EcoTrader imports
import '../../features/eco_trader/data/datasources/traders_local_data_source.dart';
import '../../features/eco_trader/data/repositories/traders_repository_impl.dart';
import '../../features/eco_trader/domain/repositories/traders_repository.dart';
import '../../features/eco_trader/domain/usecases/get_traders_usecase.dart';
import '../../features/eco_trader/domain/usecases/search_traders_usecase.dart';
import '../../features/eco_trader/presentation/bloc/traders_bloc.dart';
// EcoPoints Feature
import '../../features/ecopoints/data/datasources/ecopoints_remote_data_source.dart';
import '../../features/ecopoints/data/repositories/ecopoints_repository_impl.dart';
import '../../features/ecopoints/domain/repositories/ecopoints_repository.dart';
import '../../features/ecopoints/domain/usecases/get_current_points.dart';
import '../../features/ecopoints/domain/usecases/get_transaction_history.dart';
import '../../features/ecopoints/presentation/bloc/ecopoints_bloc.dart';
// Profile Feature
import '../../features/profile/data/datasources/profile_local_data_source.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile.dart';
import '../../features/profile/domain/usecases/update_language.dart';
import '../../features/profile/domain/usecases/update_profile.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/rewards/data/datasources/rewards_local_data_source.dart';
// Rewards Feature
import '../../features/rewards/data/datasources/rewards_remote_data_source.dart';
import '../../features/rewards/data/rewards_publish_service.dart';
import '../../features/rewards/data/repositories/rewards_repository_impl.dart';
import '../../features/rewards/domain/repositories/rewards_repository.dart';
import '../../features/rewards/domain/usecases/buy_reward_usecase.dart';
import '../../features/rewards/domain/usecases/get_bought_rewards_usecase.dart';
import '../../features/rewards/domain/usecases/get_reward_detail_usecase.dart';
import '../../features/rewards/domain/usecases/get_rewards_usecase.dart';
import '../../features/rewards/domain/usecases/update_reward_availability_usecase.dart';
import '../../features/rewards/presentation/bloc/rewards_bloc.dart';
// Product Catalog Feature
import '../../features/product_catalog/data/datasources/product_catalog_remote_data_source.dart';
import '../../features/product_catalog/data/repositories/product_catalog_repository_impl.dart';
import '../../features/product_catalog/domain/repositories/product_catalog_repository.dart';
import '../../features/product_catalog/domain/usecases/get_categories.dart';
import '../../features/product_catalog/domain/usecases/search_products.dart';
import '../../features/product_catalog/presentation/bloc/product_catalog_bloc.dart';
import '../network/network_info.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ============================================================================
  // EXTERNAL DEPENDENCIES (PRIMERO - CRÍTICO)
  // ============================================================================

  // -------------------- Shared Preferences --------------------
  // 🆕 AÑADIDO: Necesario para Profile y EcoScanner
  if (!sl.isRegistered<SharedPreferences>()) {
    final sharedPreferences = await SharedPreferences.getInstance();
    sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  }

  // -------------------- Base URL --------------------
  // 🆕 AÑADIDO: Necesario para Profile y EcoScanner
  if (!sl.isRegistered<String>(instanceName: 'baseUrl')) {
    sl.registerLazySingleton<String>(
      () => ApiConfig.baseUrl,
      instanceName: 'baseUrl',
    );
  }

  // -------------------- API Key (optional) --------------------
  if (!sl.isRegistered<String>(instanceName: 'apiKey')) {
    final apiKeyValue = dotenv.env['apiKey'] ?? dotenv.env['AI_SERVICE_API_KEY'] ?? '';
    if (apiKeyValue.isNotEmpty) {
      final display = apiKeyValue.length > 6 ? '${apiKeyValue.substring(0, 4)}...${apiKeyValue.substring(apiKeyValue.length-2)}' : '***';
      debugPrint('[DI] apiKey loaded (masked): $display');
    } else {
      debugPrint('[DI] apiKey not found in .env');
    }
    sl.registerLazySingleton<String>(
      () => apiKeyValue,
      instanceName: 'apiKey',
    );
  }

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
    sl.registerLazySingleton(http.Client.new);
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

  // -------------------- Dio --------------------
  sl.registerLazySingleton(Dio.new);

  // -------------------- Network Info --------------------
  if (!sl.isRegistered<NetworkInfo>()) {
    sl.registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(InternetConnectionChecker()),
    );
  }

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
      authLocalDataSource: sl(),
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
  // ECO TRADER FEATURE
  // ============================================================================

  // -------------------- BLoC --------------------
  sl.registerFactory(
    () => TradersBloc(
      getTradersUseCase: sl(),
      searchTradersUseCase: sl(),
    ),
  );

  // -------------------- Use Cases --------------------
  sl.registerLazySingleton(() => GetTradersUseCase(sl()));
  sl.registerLazySingleton(() => SearchTradersUseCase(sl()));

  // -------------------- Repository --------------------
  sl.registerLazySingleton<TradersRepository>(
    () => TradersRepositoryImpl(localDataSource: sl()),
  );

  // -------------------- Data Sources --------------------
  sl.registerLazySingleton<TradersLocalDataSource>(
    TradersLocalDataSourceImpl.new,
  );

  // ============================================================================
  // PROFILE FEATURE
  // ============================================================================

  // -------------------- BLoC --------------------
  sl.registerFactory(
    () => ProfileBloc(
      getProfileUseCase: sl(),
      updateProfileUseCase: sl(),
      updateLanguageUseCase: sl(),
      authLocalDataSource: sl(),
    ),
  );

  // -------------------- Use Cases --------------------
  sl.registerLazySingleton(() => GetProfile(sl()));
  sl.registerLazySingleton(() => UpdateProfile(sl()));
  sl.registerLazySingleton(() => UpdateLanguage(sl()));

  // -------------------- Repository --------------------
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // -------------------- Data Sources --------------------
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      client: sl(),
      authLocalDataSource: sl(),
      baseUrl: sl<String>(instanceName: 'baseUrl'), // ✅ Ahora existe
    ),
  );

  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(
      sharedPreferences: sl(), // ✅ Ahora existe
    ),
  );

  // ============================================================================
  // ECO SCANNER FEATURE
  // ============================================================================

  // -------------------- BLoC --------------------
  sl.registerFactory(
    () => ScannerBloc(
      scanBarcodeUseCase: sl(),
      getProductInfoUseCase: sl(),
    ),
  );

  // -------------------- Use Cases --------------------
  sl.registerLazySingleton(() => ScanBarcodeUseCase(sl()));
  sl.registerLazySingleton(() => GetProductInfoUseCase(sl()));

  // -------------------- Repository --------------------
  sl.registerLazySingleton<ScannerRepository>(
    () => ScannerRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // -------------------- Data Sources --------------------
  sl.registerLazySingleton<ScannerRemoteDataSource>(
    () => ScannerRemoteDataSourceImpl(
      client: sl(),
      authLocalDataSource: sl(),
      baseUrl: sl<String>(instanceName: 'baseUrl'), // ✅ Ahora existe
    ),
  );

  sl.registerLazySingleton<ScannerLocalDataSource>(
    () => ScannerLocalDataSourceImpl(
      sharedPreferences: sl(), // ✅ Ahora existe
    ),
  );

    // -------------------- Detect (Image detection) --------------------
  
  // Data Source
  sl.registerLazySingleton<DetectRemoteDataSource>(
    () => DetectRemoteDataSourceImpl(
      client: sl(),
      baseUrl: sl<String>(instanceName: 'baseUrl'),
      authLocalDataSource: sl(),
      apiKey: sl<String>(instanceName: 'apiKey'),
    ),
  );

  // Repository
  sl.registerLazySingleton<DetectRepository>(
    () => DetectRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Use Case
  sl.registerLazySingleton<DetectWaste>(
    () => DetectWaste(sl<DetectRepository>()),
  );

  // BLoC
  sl.registerFactory<DetectBloc>(
    () => DetectBloc(
      detectWaste: sl<DetectWaste>(),
    ),
  );

  // ============================================================================
  // REWARDS FEATURE
  // ============================================================================
  sl.registerSingleton<RewardsRemoteDataSource>(
    RewardsRemoteDataSourceImpl(
      client: sl(),
      baseUrl: sl(instanceName: 'baseUrl'),
      authLocalDataSource: sl(),
    ),
  );
  sl.registerSingleton<RewardsLocalDataSource>(
    RewardsLocalDataSourceImpl(),
  );

  // Repositories
  sl.registerSingleton<RewardsRepository>(
    RewardsRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // UseCases
  sl.registerSingleton<GetRewardsUseCase>(
    GetRewardsUseCase(sl()),
  );
  sl.registerSingleton<GetRewardDetailUseCase>(
    GetRewardDetailUseCase(sl()),
  );
  sl.registerSingleton<UpdateRewardAvailabilityUseCase>(
    UpdateRewardAvailabilityUseCase(sl()),
  );

  // Services
  sl.registerSingleton<RewardsPublishService>(
    RewardsPublishService(authLocalDataSource: sl()),
  );
  sl.registerSingleton<BuyRewardUseCase>(
    BuyRewardUseCase(sl()),
  );
  sl.registerSingleton<GetBoughtRewardsUseCase>(
    GetBoughtRewardsUseCase(sl()),
  );

  // BLoC
  sl.registerSingleton<RewardsBloc>(
    RewardsBloc(
      getRewardsUseCase: sl(),
      getRewardDetailUseCase: sl(),
      updateRewardAvailabilityUseCase: sl(),
      rewardsPublishService: sl(),
      buyRewardUseCase: sl(),
      getBoughtRewardsUseCase: sl(),
      authLocalDataSource: sl(),
    ),
  );

  // ============================================================================
  // ECOPOINTS FEATURE
  // ============================================================================
  
  // Data Sources
  sl.registerLazySingleton<EcoPointsRemoteDataSource>(
    () => EcoPointsRemoteDataSourceImpl(
      authLocalDataSource: sl(),
      client: sl(),
      baseUrl: sl<String>(instanceName: 'baseUrl'),
    ),
  );

  // Repository
  sl.registerLazySingleton<EcoPointsRepository>(
    () => EcoPointsRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetCurrentPoints>(
    () => GetCurrentPoints(sl()),
  );
  sl.registerLazySingleton<GetTransactionHistory>(
    () => GetTransactionHistory(sl()),
  );

  // BLoC
  sl.registerFactory<EcoPointsBloc>(
    () => EcoPointsBloc(
      getCurrentPoints: sl(),
      getTransactionHistory: sl(),
      getBoughtRewards: sl(),
      authLocalDataSource: sl(),
    ),
  );

  // ============================================================================
  // PRODUCT CATALOG FEATURE
  // ============================================================================
  
  // Data Sources
  sl.registerLazySingleton<ProductCatalogRemoteDataSource>(
    () => ProductCatalogRemoteDataSourceImpl(
      client: sl(),
      baseUrl: sl<String>(instanceName: 'baseUrl'),
    ),
  );

  // Repository
  sl.registerLazySingleton<ProductCatalogRepository>(
    () => ProductCatalogRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetAllProducts>(
    () => GetAllProducts(sl()),
  );
  sl.registerLazySingleton<SearchProducts>(
    () => SearchProducts(sl()),
  );

  // BLoC
  sl.registerFactory<ProductCatalogBloc>(
    () => ProductCatalogBloc(
      getAllProducts: sl(),
      searchProducts: sl(),
    ),
  );
}

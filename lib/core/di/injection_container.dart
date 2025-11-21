import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';

// EcoTrader imports
import '../../features/eco_trader/data/datasources/traders_local_data_source.dart';
import '../../features/eco_trader/data/repositories/traders_repository_impl.dart';
import '../../features/eco_trader/domain/repositories/traders_repository.dart';
import '../../features/eco_trader/domain/usecases/get_traders_usecase.dart';
import '../../features/eco_trader/domain/usecases/search_traders_usecase.dart';
import '../../features/eco_trader/presentation/bloc/traders_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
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
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

// Core
import 'core/network/api_client.dart';
import 'core/network/api_manager.dart';
import 'core/network/network_info.dart';

// ── Auth feature ──────────────────────────────────────────────────────────────
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// ── Post feature ──────────────────────────────────────────────────────────────
import 'features/post/data/datasources/post_remote_data_source.dart';
import 'features/post/data/repositories/post_repository_impl.dart';
import 'features/post/domain/repositories/post_repository.dart';
import 'features/post/domain/usecases/post_usecases.dart';
import 'features/post/presentation/bloc/post_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ─── BLoC ──────────────────────────────────────────────────────────────────
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase:          sl(),
      signUpUseCase:         sl(),
      logoutUseCase:         sl(),
      getCurrentUserUseCase: sl(),
    ),
  );
  sl.registerFactory(() => PostBloc(getPostsUseCase: sl()));

  // ─── Auth Use Cases ────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  // ─── Post Use Cases ────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetPostsUseCase(sl()));
  sl.registerLazySingleton(() => AddPostUseCase(sl()));
  sl.registerLazySingleton(() => DeletePostUseCase(sl()));

  // ─── Repositories ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<PostRepository>(
    () => PostRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // ─── Data Sources ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl()),
  );
  sl.registerLazySingleton<PostRemoteDataSource>(
    () => PostRemoteDataSourceImpl(apiManager: sl()),
  );

  // ─── Core ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  /// Global [ApiManager] — one instance shared by every feature.
  /// Gets the Dio singleton (with Auth + Logging + Error interceptors).
  sl.registerLazySingleton(() => ApiManager(dio: sl()));

  // ─── External ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => InternetConnectionChecker.createInstance());

  /// Single Dio instance — configured in [ApiClient] with:
  ///   • baseUrl = AppConstants.baseUrl
  ///   • AuthInterceptor → LoggingInterceptor → ErrorInterceptor
  sl.registerLazySingleton(() => ApiClient.instance);
}

import 'package:get_it/get_it.dart';
import '../core/settings/app_settings.dart';
import '../features/novel/data/repositories/novel_repository_impl.dart';
import '../features/novel/domain/repositories/novel_repository.dart';
import '../features/novel/domain/usecases/novel_usecases.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  sl.registerLazySingleton(() => AppSettings());

  // Repository
  sl.registerLazySingleton<NovelRepository>(() => NovelRepositoryImpl());

  // Use Case
  sl.registerLazySingleton(() => GetNovels(sl()));
  sl.registerLazySingleton(() => SaveNovels(sl()));
  sl.registerLazySingleton(() => ImportNovel(sl()));
  sl.registerLazySingleton(() => LoadContent(sl()));
}

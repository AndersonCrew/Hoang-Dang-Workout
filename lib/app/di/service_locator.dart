import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/services/haptic_service.dart';
import '../../core/services/music_player_service.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/workout/viewmodels/workout_view_model.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  await Hive.initFlutter();

  final settingsBox = await Hive.openBox<dynamic>('settings_box');

  getIt
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSource(settingsBox),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(getIt<SettingsLocalDataSource>()),
    )
    ..registerLazySingleton<HapticService>(HapticService.new)
    ..registerLazySingleton<MusicPlayerService>(MusicPlayerService.new)
    ..registerFactory(
      () => WorkoutViewModel(
        settingsRepository: getIt<SettingsRepository>(),
        hapticService: getIt<HapticService>(),
        musicPlayerService: getIt<MusicPlayerService>(),
      ),
    );
}

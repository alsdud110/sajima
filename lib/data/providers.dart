import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/env.dart';
import 'models.dart';
import 'repository.dart';
import 'sample_repository.dart';

/// main() 에서 미리 열어 override 한다.
final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('override in main'));

final repositoryProvider = Provider<RentalRepository>(
  (ref) => Env.hasBackend ? SupabaseRepository() : SampleRepository(),
);

final isSampleModeProvider = Provider<bool>((ref) => ref.watch(repositoryProvider).isSample);

final dataStatusProvider = FutureProvider<DataStatus>((ref) => ref.watch(repositoryProvider).status());

final regionsProvider = FutureProvider<List<Region>>((ref) => ref.watch(repositoryProvider).regions());

final itemDetailProvider = FutureProvider.autoDispose.family<ItemDetail?, String>(
  (ref, id) => ref.watch(repositoryProvider).detail(id),
);

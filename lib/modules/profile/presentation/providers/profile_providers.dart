import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/providers.dart';
import '../../../auth/domain/entities/store.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/delivery_rate.dart';
import '../../domain/repositories/profile_repository.dart';
import '../controllers/profile_controller.dart';
import '../controllers/store_settings_controller.dart';
import '../controllers/logistics_controller.dart';
export '../controllers/profile_form_controller.dart';
import '../../domain/services/profile_service.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ProfileRepositoryImpl(client);
});

final profileServiceProvider = Provider<ProfileService>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return ProfileService(repository);
});

final profileControllerProvider =
    AsyncNotifierProvider.autoDispose<ProfileController, UserProfile>(() {
  return ProfileController();
});

final storeSettingsControllerProvider =
    AsyncNotifierProvider.autoDispose<StoreSettingsController, Store>(() {
  return StoreSettingsController();
});

final logisticsControllerProvider =
    AsyncNotifierProvider.autoDispose<LogisticsController, List<DeliveryRate>>(
        () {
  return LogisticsController();
});

final wilayasProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  return ref.watch(profileRepositoryProvider).getWilayas();
});

final communesProvider = FutureProvider.autoDispose.family<List<String>, String>((ref, wilayaName) async {
  return ref.watch(profileRepositoryProvider).getCommunes(wilayaName);
});

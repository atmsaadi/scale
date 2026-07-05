import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/delivery_rate.dart';
import '../../domain/repositories/profile_repository.dart';
import '../providers/profile_providers.dart';

class LogisticsController extends AutoDisposeAsyncNotifier<List<DeliveryRate>> {
  late final ProfileRepository _repository;

  @override
  Future<List<DeliveryRate>> build() async {
    _repository = ref.watch(profileRepositoryProvider);
    
    // INGÉNIERIE : On attend que la boutique soit chargée avant de récupérer les tarifs
    final store = await ref.watch(storeSettingsControllerProvider.future);
    
    return await _repository.getDeliveryRates(store.id);
  }

  Future<void> addRate(DeliveryRate rate) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.addDeliveryRate(rate);
      return await _repository.getDeliveryRates(rate.storeId);
    });
  }

  Future<void> updateRate(DeliveryRate rate) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.updateDeliveryRate(rate);
      return await _repository.getDeliveryRates(rate.storeId);
    });
  }

  Future<void> deleteRate(String rateId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.deleteDeliveryRate(rateId);
      final store = await ref.read(storeSettingsControllerProvider.future);
      return await _repository.getDeliveryRates(store.id);
    });
  }
}

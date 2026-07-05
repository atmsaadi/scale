import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/entities/store.dart';
import '../../domain/repositories/profile_repository.dart';
import '../providers/profile_providers.dart';

class StoreSettingsController extends AutoDisposeAsyncNotifier<Store> {
  late final ProfileRepository _repository;

  @override
  Future<Store> build() async {
    _repository = ref.watch(profileRepositoryProvider);
    
    // INGÉNIERIE : On attend que le profil soit chargé avant de récupérer la boutique
    final user = await ref.watch(profileControllerProvider.future);
    
    final store = await _repository.getStoreForUser(user.id);
    if (store == null) throw Exception("Boutique non trouvée");
    return store;
  }

  Future<void> updateStore({
    String? name,
    String? description,
    String? phone,
    String? whatsapp,
    File? logoFile,
    File? bannerFile,
    String? facebookUrl,
    String? instagramUrl,
    String? tiktokUrl,
    bool? isDeliveryEnabled,
    bool? isFreeDeliveryEnabled,
    String? deliveryNotes,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      String? logoUrl;
      String? bannerUrl;
      
      if (logoFile != null) {
        logoUrl = await _repository.uploadImage(logoFile, 'logos');
      }
      if (bannerFile != null) {
        bannerUrl = await _repository.uploadImage(bannerFile, 'banners');
      }

      return await _repository.updateStore(
        name: name,
        description: description,
        phone: phone,
        whatsapp: whatsapp,
        logoUrl: logoUrl,
        bannerUrl: bannerUrl,
        facebookUrl: facebookUrl,
        instagramUrl: instagramUrl,
        tiktokUrl: tiktokUrl,
        isDeliveryEnabled: isDeliveryEnabled,
        isFreeDeliveryEnabled: isFreeDeliveryEnabled,
        deliveryNotes: deliveryNotes,
      );
    });
  }
}

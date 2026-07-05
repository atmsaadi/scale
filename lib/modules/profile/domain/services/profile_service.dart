import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/entities/store.dart';
import '../../presentation/controllers/profile_form_controller.dart';
import '../repositories/profile_repository.dart';

class ProfileService {
  final ProfileRepository _repository;

  const ProfileService(this._repository);

  Future<void> saveChanges({
    required UserProfile initialProfile,
    required Store initialStore,
    required ProfileFormState formState,
  }) async {
    // 1. Upload images first if any
    String? avatarUrl;
    String? logoUrl;
    String? bannerUrl;

    if (formState.avatarFile != null) {
      avatarUrl = await _repository.uploadImage(formState.avatarFile!, 'avatars');
    }
    if (formState.logoFile != null) {
      logoUrl = await _repository.uploadImage(formState.logoFile!, 'logos');
    }
    if (formState.bannerFile != null) {
      bannerUrl = await _repository.uploadImage(formState.bannerFile!, 'banners');
    }

    // 2. Update Profile if changed
    final profileChanged = 
        formState.firstname != initialProfile.firstname ||
        formState.lastname != initialProfile.lastname ||
        formState.phone != initialProfile.phone ||
        avatarUrl != null;

    if (profileChanged) {
      await _repository.updateProfile(
        firstname: formState.firstname != initialProfile.firstname ? formState.firstname : null,
        lastname: formState.lastname != initialProfile.lastname ? formState.lastname : null,
        phone: formState.phone != initialProfile.phone ? formState.phone : null,
        avatarUrl: avatarUrl,
      );
    }

    // 3. Update Store if changed
    final storeChanged = 
        formState.storeName != initialStore.name ||
        formState.storeDescription != initialStore.description ||
        formState.facebookUrl != initialStore.facebookUrl ||
        formState.instagramUrl != initialStore.instagramUrl ||
        formState.tiktokUrl != initialStore.tiktokUrl ||
        logoUrl != null ||
        bannerUrl != null;

    if (storeChanged) {
      await _repository.updateStore(
        name: formState.storeName != initialStore.name ? formState.storeName : null,
        description: formState.storeDescription != initialStore.description ? formState.storeDescription : null,
        facebookUrl: formState.facebookUrl != initialStore.facebookUrl ? formState.facebookUrl : null,
        instagramUrl: formState.instagramUrl != initialStore.instagramUrl ? formState.instagramUrl : null,
        tiktokUrl: formState.tiktokUrl != initialStore.tiktokUrl ? formState.tiktokUrl : null,
        isDeliveryEnabled: formState.isDeliveryEnabled != initialStore.isDeliveryEnabled ? formState.isDeliveryEnabled : null,
        isFreeDeliveryEnabled: formState.isFreeDeliveryEnabled != initialStore.isFreeDeliveryEnabled ? formState.isFreeDeliveryEnabled : null,
        deliveryNotes: formState.deliveryNotes != initialStore.deliveryNotes ? formState.deliveryNotes : null,
        logoUrl: logoUrl,
        bannerUrl: bannerUrl,
      );
    }
  }
}

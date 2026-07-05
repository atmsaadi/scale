import 'dart:io';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/entities/store.dart';
import '../entities/delivery_rate.dart';

abstract class ProfileRepository {
  Future<UserProfile> updateProfile({
    String? firstname,
    String? lastname,
    String? phone,
    String? avatarUrl,
  });

  Future<Store> updateStore({
    String? name,
    String? description,
    String? phone,
    String? whatsapp,
    String? logoUrl,
    String? bannerUrl,
    String? facebookUrl,
    String? instagramUrl,
    String? tiktokUrl,
    bool? isDeliveryEnabled,
    bool? isFreeDeliveryEnabled,
    String? deliveryNotes,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<String> uploadImage(File file, String path);

  Future<UserProfile?> getCurrentUser();
  Future<Store?> getStoreForUser(String userId);

  // Logistics
  Future<List<DeliveryRate>> getDeliveryRates(String storeId);
  Future<DeliveryRate> addDeliveryRate(DeliveryRate rate);
  Future<DeliveryRate> updateDeliveryRate(DeliveryRate rate);
  Future<void> deleteDeliveryRate(String rateId);

  // Algeria Regions
  Future<List<String>> getWilayas();
  Future<List<String>> getCommunes(String wilayaName);
}

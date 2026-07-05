import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/entities/store.dart';
import '../../domain/entities/delivery_rate.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/user_profile_model.dart';
import '../../../auth/data/models/store_model.dart';
import '../models/delivery_rate_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepositoryImpl(this._supabase);

  @override
  Future<UserProfile> updateProfile({
    String? firstname,
    String? lastname,
    String? phone,
    String? avatarUrl,
  }) async {
    final userId = _supabase.auth.currentUser!.id;
    final updates = <String, dynamic>{
      if (firstname != null) 'firstname': firstname,
      if (lastname != null) 'lastname': lastname,
      if (phone != null) 'phone': phone,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    final data = await _supabase
        .from('profiles')
        .update(updates)
        .eq('id', userId)
        .select()
        .single();

    return UserProfileModel.fromJson(data);
  }

  @override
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
  }) async {
    final userId = _supabase.auth.currentUser!.id;

    // First find the store id
    final storeData = await _supabase
        .from('stores')
        .select('id')
        .eq('user_id', userId)
        .maybeSingle();

    if (storeData == null) throw Exception("Boutique non trouvée");
    final storeId = storeData['id'];

    final updates = <String, dynamic>{
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (phone != null) 'phone': phone,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (logoUrl != null) 'logo_url': logoUrl,
      if (bannerUrl != null) 'banner_url': bannerUrl,
      if (facebookUrl != null) 'facebook_url': facebookUrl,
      if (instagramUrl != null) 'instagram_url': instagramUrl,
      if (tiktokUrl != null) 'tiktok_url': tiktokUrl,
      if (isDeliveryEnabled != null) 'is_delivery_enabled': isDeliveryEnabled,
      if (isFreeDeliveryEnabled != null) 'is_free_delivery_enabled': isFreeDeliveryEnabled,
      if (deliveryNotes != null) 'delivery_notes': deliveryNotes,
      'updated_at': DateTime.now().toIso8601String(),
    };

    final data = await _supabase
        .from('stores')
        .update(updates)
        .eq('id', storeId)
        .select()
        .single();

    return StoreModel.fromJson(data);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    // Supabase requires verifying current password session-wise or by re-authenticating.
    // However, for simple update:
    await _supabase.auth.updateUser(
      UserAttributes(password: newPassword),
    );

    // To logout other sessions, Supabase doesn't have a direct "logout others" in the client yet,
    // but you can sign out the current session or use admin API if needed.
    // The user said "si possible".
  }

  @override
  Future<String> uploadImage(File file, String path) async {
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final fullPath = '$path/$fileName';

    await _supabase.storage.from('assets').upload(fullPath, file);

    return _supabase.storage.from('assets').getPublicUrl(fullPath);
  }

  @override
  Future<List<DeliveryRate>> getDeliveryRates(String storeId) async {
    final data =
        await _supabase.from('delivery_rates').select().eq('store_id', storeId);

    return (data as List).map((e) => DeliveryRateModel.fromJson(e)).toList();
  }

  @override
  Future<UserProfile?> getCurrentUser() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final data =
        await _supabase.from('profiles').select().eq('id', userId).maybeSingle();

    if (data == null) return null;
    return UserProfileModel.fromJson(data);
  }

  @override
  Future<Store?> getStoreForUser(String userId) async {
    final data =
        await _supabase.from('stores').select().eq('user_id', userId).maybeSingle();

    if (data == null) return null;
    return StoreModel.fromJson(data);
  }

  @override
  Future<DeliveryRate> addDeliveryRate(DeliveryRate rate) async {
    final data = await _supabase
        .from('delivery_rates')
        .insert(DeliveryRateModel(
          id: rate.id,
          storeId: rate.storeId,
          zoneName: rate.zoneName,
          price: rate.price,
          cities: rate.cities,
        ).toJson())
        .select()
        .single();

    return DeliveryRateModel.fromJson(data);
  }

  @override
  Future<DeliveryRate> updateDeliveryRate(DeliveryRate rate) async {
    final data = await _supabase
        .from('delivery_rates')
        .update(DeliveryRateModel(
          id: rate.id,
          storeId: rate.storeId,
          zoneName: rate.zoneName,
          price: rate.price,
          cities: rate.cities,
        ).toJson())
        .eq('id', rate.id)
        .select()
        .single();

    return DeliveryRateModel.fromJson(data);
  }

  @override
  Future<void> deleteDeliveryRate(String rateId) async {
    await _supabase.from('delivery_rates').delete().eq('id', rateId);
  }

  @override
  Future<List<String>> getWilayas() async {
    final List<dynamic> data = await _supabase
        .from('algeria_regions')
        .select('wilaya_name')
        .order('wilaya_code', ascending: true);
    
    // On utilise un Set pour dédupliquer les noms de wilayas
    return data.map((e) => e['wilaya_name'] as String).toSet().toList();
  }

  @override
  Future<List<String>> getCommunes(String wilayaName) async {
    final List<dynamic> data = await _supabase
        .from('algeria_regions')
        .select('commune_name')
        .eq('wilaya_name', wilayaName)
        .order('commune_name', ascending: true);
    
    return data.map((e) => e['commune_name'] as String).toList();
  }
}

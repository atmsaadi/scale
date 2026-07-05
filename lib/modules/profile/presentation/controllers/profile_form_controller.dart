import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/entities/store.dart';
import '../../domain/entities/delivery_rate.dart';

class ProfileFormState extends Equatable {
  final String? firstname;
  final String? lastname;
  final String? phone;
  final File? avatarFile;
  
  final String? storeName;
  final String? storeDescription;
  final String? storePhone;
  final String? storeWhatsapp;
  final File? logoFile;
  final File? bannerFile;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? tiktokUrl;

  final bool isDeliveryEnabled;
  final bool isFreeDeliveryEnabled;
  final String? deliveryNotes;

  final List<DeliveryRate>? deliveryRates;

  final bool hasChanges;

  const ProfileFormState({
    this.firstname,
    this.lastname,
    this.phone,
    this.avatarFile,
    this.storeName,
    this.storeDescription,
    this.storePhone,
    this.storeWhatsapp,
    this.logoFile,
    this.bannerFile,
    this.facebookUrl,
    this.instagramUrl,
    this.tiktokUrl,
    this.isDeliveryEnabled = false,
    this.isFreeDeliveryEnabled = false,
    this.deliveryNotes,
    this.deliveryRates,
    this.hasChanges = false,
  });

  ProfileFormState copyWith({
    String? firstname,
    String? lastname,
    String? phone,
    File? avatarFile,
    String? storeName,
    String? storeDescription,
    String? storePhone,
    String? storeWhatsapp,
    File? logoFile,
    File? bannerFile,
    String? facebookUrl,
    String? instagramUrl,
    String? tiktokUrl,
    bool? isDeliveryEnabled,
    bool? isFreeDeliveryEnabled,
    String? deliveryNotes,
    List<DeliveryRate>? deliveryRates,
    bool? hasChanges,
  }) {
    return ProfileFormState(
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      avatarFile: avatarFile ?? this.avatarFile,
      storeName: storeName ?? this.storeName,
      storeDescription: storeDescription ?? this.storeDescription,
      storePhone: storePhone ?? this.storePhone,
      storeWhatsapp: storeWhatsapp ?? this.storeWhatsapp,
      logoFile: logoFile ?? this.logoFile,
      bannerFile: bannerFile ?? this.bannerFile,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      tiktokUrl: tiktokUrl ?? this.tiktokUrl,
      isDeliveryEnabled: isDeliveryEnabled ?? this.isDeliveryEnabled,
      isFreeDeliveryEnabled: isFreeDeliveryEnabled ?? this.isFreeDeliveryEnabled,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      deliveryRates: deliveryRates ?? this.deliveryRates,
      hasChanges: hasChanges ?? true,
    );
  }

  @override
  List<Object?> get props => [
    firstname, lastname, phone, avatarFile,
    storeName, storeDescription, storePhone, storeWhatsapp,
    logoFile, bannerFile, facebookUrl, instagramUrl, tiktokUrl,
    isDeliveryEnabled, isFreeDeliveryEnabled, deliveryNotes,
    deliveryRates, hasChanges
  ];
}

class ProfileFormController extends StateNotifier<ProfileFormState> {
  ProfileFormController() : super(const ProfileFormState());

  void init(UserProfile profile, Store store, List<DeliveryRate> rates) {
    state = ProfileFormState(
      firstname: profile.firstname,
      lastname: profile.lastname,
      phone: profile.phone,
      storeName: store.name,
      storeDescription: store.description,
      storePhone: store.phone,
      storeWhatsapp: store.whatsapp,
      facebookUrl: store.facebookUrl,
      instagramUrl: store.instagramUrl,
      tiktokUrl: store.tiktokUrl,
      isDeliveryEnabled: store.isDeliveryEnabled,
      isFreeDeliveryEnabled: store.isFreeDeliveryEnabled,
      deliveryNotes: store.deliveryNotes,
      deliveryRates: rates,
      hasChanges: false,
    );
  }

  void updateFirstname(String val) => state = state.copyWith(firstname: val);
  void updateLastname(String val) => state = state.copyWith(lastname: val);
  void updatePhone(String val) => state = state.copyWith(phone: val);
  void updateAvatar(File file) => state = state.copyWith(avatarFile: file);

  void updateStoreName(String val) => state = state.copyWith(storeName: val);
  void updateStoreDescription(String val) => state = state.copyWith(storeDescription: val);
  void updateLogo(File file) => state = state.copyWith(logoFile: file);
  void updateBanner(File file) => state = state.copyWith(bannerFile: file);
  void updateFacebook(String val) => state = state.copyWith(facebookUrl: val);
  void updateInstagram(String val) => state = state.copyWith(instagramUrl: val);
  void updateTiktok(String val) => state = state.copyWith(tiktokUrl: val);
  
  void updateDeliveryEnabled(bool val) => state = state.copyWith(isDeliveryEnabled: val);
  void updateFreeDeliveryEnabled(bool val) => state = state.copyWith(isFreeDeliveryEnabled: val);
  void updateDeliveryNotes(String val) => state = state.copyWith(deliveryNotes: val);
  
  void updateDeliveryRates(List<DeliveryRate> rates) => state = state.copyWith(deliveryRates: rates);

  void resetChanges() => state = state.copyWith(hasChanges: false);
}

final profileFormControllerProvider = StateNotifierProvider.autoDispose<ProfileFormController, ProfileFormState>((ref) {
  return ProfileFormController();
});

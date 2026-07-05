import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../providers/profile_providers.dart';

class ProfileController extends AutoDisposeAsyncNotifier<UserProfile> {
  late final ProfileRepository _repository;

  @override
  Future<UserProfile> build() async {
    _repository = ref.watch(profileRepositoryProvider);
    final user = await _repository.getCurrentUser();
    if (user == null) throw Exception("Utilisateur non connecté");
    return user;
  }

  Future<void> updateProfile({
    String? firstname,
    String? lastname,
    String? phone,
    File? avatarFile,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      String? avatarUrl;
      if (avatarFile != null) {
        avatarUrl = await _repository.uploadImage(avatarFile, 'avatars');
      }
      
      return await _repository.updateProfile(
        firstname: firstname,
        lastname: lastname,
        phone: phone,
        avatarUrl: avatarUrl,
      );
    });
  }
}

import '../models/user_profile.dart';
import 'storage_service.dart';

class UserService {
  final StorageService _storage = StorageService();

  Future<void> saveUserProfile(UserProfile profile) async {
    await _storage.saveProfile(profile);
  }

  Future<UserProfile?> getUserProfile() async {
    return await _storage.getProfile();
  }

  Future<bool> hasProfile() async {
    final profile = await getUserProfile();
    return profile != null;
  }
}
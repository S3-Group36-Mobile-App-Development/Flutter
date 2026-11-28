import '../entities/profile.dart';

abstract class ProfileRepository {
  Future<Profile?> getCachedProfile(String userId);

  Future<Profile> fetchProfile(String userId);

  Future<List<Institution>> getInstitutions({bool forceRefresh = false});

  Future<ProfileSyncReport> saveChanges({
    required String userId,
    required Profile updated,
    required ProfileChanges changes,
    required bool online,
  });

  Future<bool> hasPendingChanges(String userId);

  Future<ProfileSyncReport> syncPendingChanges(String userId);

  Future<void> deleteAccount(String userId);

  Future<void> clearLocal(String userId);
}

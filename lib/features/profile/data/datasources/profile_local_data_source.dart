import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<ProfileModel?> getCachedProfile();
  Future<void> cacheProfile(ProfileModel profile);
  Future<void> clearCachedProfile();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String CACHED_PROFILE = 'CACHED_PROFILE';

  ProfileLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<ProfileModel?> getCachedProfile() async {
    try {
      final jsonString = sharedPreferences.getString(CACHED_PROFILE);
      if (jsonString != null) {
        return ProfileModel.fromJson(json.decode(jsonString));
      }
      return null;
    } catch (e) {
      throw CacheException();
    }
  }

  @override
  Future<void> cacheProfile(ProfileModel profile) async {
    try {
      await sharedPreferences.setString(
        CACHED_PROFILE,
        json.encode(profile.toJson()),
      );
    } catch (e) {
      throw CacheException();
    }
  }

  @override
  Future<void> clearCachedProfile() async {
    try {
      await sharedPreferences.remove(CACHED_PROFILE);
    } catch (e) {
      throw CacheException();
    }
  }
}

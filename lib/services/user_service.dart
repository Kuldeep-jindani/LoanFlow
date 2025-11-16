import 'dart:convert';
import 'package:loanflow/models/user_model.dart';
import 'package:loanflow/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';

class UserService {
  static const String _storageKey = 'current_user';

  static Future<void> initializeSampleData() async {
    final existingUser = await getCurrentUser();
    if (existingUser == null) {
      final sampleUser = UserModel(
        id: 'user_001',
        name: 'Rajesh Kumar',
        email: 'rajesh.kumar@bank.com',
        phone: '+91 98765 43210',
        createdAt: DateTime.now().subtract(Duration(days: 90)),
        updatedAt: DateTime.now(),
      );
      await saveUser(sampleUser);
    }
  }

  static Future<bool> saveUser(UserModel user) async {
    try {
      final jsonString = jsonEncode(user.toJson());
      return await LocalStorageService.saveString(_storageKey, jsonString);
    } catch (e) {
      debugPrint('Error saving user: $e');
      return false;
    }
  }

  static Future<UserModel?> getCurrentUser() async {
    try {
      final jsonString = LocalStorageService.getString(_storageKey);
      if (jsonString != null) {
        final json = jsonDecode(jsonString);
        return UserModel.fromJson(json);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting current user: $e');
      return null;
    }
  }

  static Future<bool> updateUser(UserModel user) async => await saveUser(user.copyWith(updatedAt: DateTime.now()));

  static Future<bool> deleteUser() async => await LocalStorageService.remove(_storageKey);
}

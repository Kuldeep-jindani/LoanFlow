import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class LocalStorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<bool> saveString(String key, String value) async {
    try {
      return await _prefs.setString(key, value);
    } catch (e) {
      debugPrint('Error saving string: $e');
      return false;
    }
  }

  static String? getString(String key) {
    try {
      return _prefs.getString(key);
    } catch (e) {
      debugPrint('Error getting string: $e');
      return null;
    }
  }

  static Future<bool> saveList(String key, List<String> value) async {
    try {
      return await _prefs.setStringList(key, value);
    } catch (e) {
      debugPrint('Error saving list: $e');
      return false;
    }
  }

  static List<String>? getList(String key) {
    try {
      return _prefs.getStringList(key);
    } catch (e) {
      debugPrint('Error getting list: $e');
      return null;
    }
  }

  static Future<bool> remove(String key) async {
    try {
      return await _prefs.remove(key);
    } catch (e) {
      debugPrint('Error removing key: $e');
      return false;
    }
  }

  static Future<bool> clear() async {
    try {
      return await _prefs.clear();
    } catch (e) {
      debugPrint('Error clearing storage: $e');
      return false;
    }
  }
}

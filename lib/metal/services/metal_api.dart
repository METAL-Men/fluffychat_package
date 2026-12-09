// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/metal/models/metal_member.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http; // Add standard http import
import 'package:shared_preferences/shared_preferences.dart';

class MetalApi {
  final String baseUrl = AppConfig.metalApiUrl;
  final String authToken = AppConfig.metalMatrixApiToken;
  static String cacheTimeKey = 'lastCacheTime';

  Future<MetalMember> fetchMetalMemberProfile(String usernameOrEmail) async {
    Box<MetalMember>? box;
    try {
      box = await Hive.openBox<MetalMember>(AppConfig.metalMembersHiveBox);
      final cachedData = box.get(usernameOrEmail);

      if (cachedData != null) {
        return cachedData;
      }

      final url = '$baseUrl/matrix/profile/$usernameOrEmail';
      final headers = {'Authorization': 'Bearer $authToken'};

      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final metalMember = MetalMember.fromJson(data);
        box.put(usernameOrEmail, metalMember);
        return metalMember;
      } else {
        throw Exception('Failed to fetch metal member profile');
      }
    } finally {
      // Ensure box is always closed, even if errors occur
      await box?.close();
    }
  }

  Future<String> getResetPasswordLink(String usernameOrEmail) async {
    final url = '$baseUrl/matrix/reset-password/$usernameOrEmail';
    final headers = {'Authorization': 'Bearer $authToken'};

    final response = await http.get(Uri.parse(url), headers: headers);

    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception('Failed to fetch password reset link');
    }
  }

  static Future<bool> isCacheValid() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastCacheTime = prefs.getInt(cacheTimeKey);
      final currentTime = DateTime.now().millisecondsSinceEpoch;

      // Define your cache expiration time (e.g., 1 hour in milliseconds)
      const expirationTime = 1 * 60 * 60 * 1000;

      return lastCacheTime != null &&
          currentTime - lastCacheTime < expirationTime;
    } catch (e) {
      // If we can't check cache validity, assume cache is invalid and should be cleared
      // This ensures we don't block app initialization
      // ignore: avoid_print
      print('MetalApi.isCacheValid: Error checking cache validity: $e');
      return false;
    }
  }

  static Future<void> clearCache() async {
    try {
      final box = await Hive.openBox(
        AppConfig.metalMembersHiveBox,
      ); // Replace with your actual cache box name
      await box.clear();
      await box.close();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Silently handle cache clearing errors - cache operations are non-critical
      // Log error for debugging but don't throw to prevent app initialization failure
      // ignore: avoid_print
      print('MetalApi.clearCache: Error clearing cache: $e');
    }
  }
}

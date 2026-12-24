import 'dart:convert';

import 'package:ehr_application/users/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RememberUserPrefs {
  static User? _sessionUser;

  static User? get cachedUser => _sessionUser;

  // Save or Remember User-Info
  static Future<void> storeUserInfo(
    User userInfo, {
    bool rememberMe = true,
  }) async {
    _sessionUser = userInfo;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    if (rememberMe) {
      String userJsonData = jsonEncode(userInfo.toJson());
      await preferences.setString("currentUser", userJsonData);
    } else {
      await preferences.remove("currentUser");
    }
  }

  // Read or Get User Info
  static Future<User?> readUserInfo() async {
    if (_sessionUser != null) {
      return _sessionUser;
    }

    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? userInfo = preferences.getString("currentUser");

    if (userInfo != null) {
      try {
        final decoded = jsonDecode(userInfo);
        if (decoded is Map<String, dynamic>) {
          _sessionUser = User.fromJson(decoded);
        } else if (decoded is Map) {
          _sessionUser = User.fromJson(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {
        await preferences.remove("currentUser");
        _sessionUser = null;
      }
    }

    return _sessionUser;
  }

  static Future<void> updateStoredUserProfile({
    required String userName,
    required String userEmail,
  }) async {
    final current = _sessionUser ?? await readUserInfo();
    if (current == null) return;

    final updated = User(
      current.user_id,
      userName,
      userEmail,
      '',
    );
    _sessionUser = updated;

    SharedPreferences preferences = await SharedPreferences.getInstance();
    if (preferences.containsKey("currentUser")) {
      await preferences.setString("currentUser", jsonEncode(updated.toJson()));
    }
  }

  // Remove User Info / Logout
  static Future<void> removeUserInfo() async {
    _sessionUser = null;
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove("currentUser");
  }
}
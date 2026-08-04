import 'dart:convert';

import 'package:ehr_application/users/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RememberUserPrefs {

  // Save or Remember User-Info
  static Future<void> storeUserInfo(User userInfo) async {
    SharedPreferences preferences =
        await SharedPreferences.getInstance();

    String userJsonData = jsonEncode(userInfo.toJson());

    await preferences.setString("currentUser", userJsonData);
  }

  // Read or Get User Info
  static Future<User?> readUserInfo() async {
    User? currentUserInfo;

    SharedPreferences preferences =
        await SharedPreferences.getInstance();

    String? userInfo =
        preferences.getString("currentUser");

    if (userInfo != null) {
      Map<String, dynamic> userDataMap =
          jsonDecode(userInfo);

      currentUserInfo = User.fromJson(userDataMap);
    }

    return currentUserInfo;
  }

  // Remove User Info / Logout
  static Future<void> removeUserInfo() async {
    SharedPreferences preferences =
        await SharedPreferences.getInstance();

    await preferences.remove("currentUser");
  }
}
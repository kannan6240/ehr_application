import 'package:ehr_application/users/user_model.dart';
import 'package:ehr_application/users/user_preferences.dart';
import 'package:get/get.dart';

class CurrentUser extends GetxController{
  final Rx<User> _currentUser = User(0, '', '', '').obs;

  User get user => _currentUser.value;

  Future<void> getUserInfo() async {
    User? getUserInfoFromLocalStorage = await RememberUserPrefs.readUserInfo();
    _currentUser.value = getUserInfoFromLocalStorage ?? User(0, '', '', '');
  }
}
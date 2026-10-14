import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/model/user_codes_model.dart';

class UserSelectionController extends GetxController {
  var selectedUserName = ''.obs;
  var selectedUserCode = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize with current values from SharedPreferences
    loadSelectedUser();
  }

  void loadSelectedUser() {
    String? savedUserName =
        AppConstants.sharedPreference.read("selectedUserName");
    String? savedUserCode =
        AppConstants.sharedPreference.read("selectedUserCode");

    // If no user is selected, try to auto-select the first user from the code list
    if (savedUserName == null ||
        savedUserCode == null ||
        savedUserName.isEmpty ||
        savedUserCode.isEmpty) {
      _autoSelectFirstUser();
    } else {
      selectedUserName.value = savedUserName;
      selectedUserCode.value = savedUserCode;
    }
  }

  void _autoSelectFirstUser() {
    try {
      // Get the user codes from SharedPreferences
      String? userCodesJson = AppConstants.sharedPreference.read('userCodes');
      if (userCodesJson != null && userCodesJson.isNotEmpty) {
        List<UserCodes> codes = userCodesFromJson(userCodesJson);
        if (codes.isNotEmpty) {
          // Select the first user
          UserCodes firstUser = codes[0];
          updateSelectedUser(firstUser.name, firstUser.rCode);

          // Also update other related SharedPreferences
          AppConstants.sharedPreference.write("aCode", firstUser.rCode);
          AppConstants.sharedPreference.write("selectedUser", firstUser);
        } else {
          // Fallback if no codes available
          selectedUserName.value = 'User';
          selectedUserCode.value = 'Code';
        }
      } else {
        // Fallback if no codes available
        selectedUserName.value = 'User';
        selectedUserCode.value = 'Code';
      }
    } catch (e) {
      // Fallback in case of any error
      selectedUserName.value = 'User';
      selectedUserCode.value = 'Code';
    }
  }

  void updateSelectedUser(String name, String code) {
    selectedUserName.value = name;
    selectedUserCode.value = code;

    // Also update SharedPreferences
    AppConstants.sharedPreference.write("selectedUserName", name);
    AppConstants.sharedPreference.write("selectedUserCode", code);
  }

  // Method to refresh the selection (useful after login or when user codes change)
  void refreshSelection() {
    loadSelectedUser();
  }
}

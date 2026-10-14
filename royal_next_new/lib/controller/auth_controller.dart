import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/user_selection_controller.dart';
import 'package:royal_next_app/model/login_response_model.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;
  //var response = LoginResponse(success: 'ee', error: 'ee', key: 'ee').obs;
  var response = LoginResponse(success: 'ee', key: 'ee').obs;

  var codeResponse = <UserCodes>[];

  LoginResponse get signInResponse {
    return response.value;
  }

  List<UserCodes> get userCodeResponse {
    return codeResponse;
  }

  Future<bool> fetchLoginInfo(String mobileNo, String password) async {
    try {
      isLoading(true);
      Get.dialog(
          Center(
              child: CustomCircularProgressIndicator(
            logo: Image.asset('assets/logo/icon.png'),
            strokeWidth: 4.0,
            color1: Colors.blue,
            color2: Colors.red,
          )),
          barrierDismissible: false);
      final LoginResponse response =
          await RemoteService.fetchUser(mobileNo, password);
      if (response.key == "Not Found") {
        Get.back();
        AppConstants.errorSnackBar(
          msg: response.success,
        );
        return false;
      }

      //print("response: " + response.success);
      this.response.value = response;
      AppConstants.sharedPreference.write("key", response.key);
      AppConstants.sharedPreference.write("mobile", mobileNo);
      final codeResponse = await RemoteService.fetchCodes();
      this.codeResponse = codeResponse!;
      AppConstants.sharedPreference.write("aCode", userCodeResponse[0].rCode);
      AppConstants.sharedPreference.write("selectedUser", userCodeResponse[0]);
      AppConstants.sharedPreference
          .write("selectedUserName", userCodeResponse[0].name);
      AppConstants.sharedPreference
          .write("selectedUserCode", userCodeResponse[0].rCode);
      AppConstants.sharedPreference
          .write("userCodes", userCodesToJson(userCodeResponse));

      // Update the UserSelectionController with the first user
      try {
        final userController = Get.find<UserSelectionController>();
        userController.updateSelectedUser(
            userCodeResponse[0].name, userCodeResponse[0].rCode);
      } catch (e) {
        // Controller might not be initialized yet, that's okay
      }

      if (AppConstants.sharedPreference.read("key") != null) {
        Get.back();
        if (Get.context != null) {
          //Get.offAll(() => const Onboarding());
          return true;
        }
      } else {
        Get.back();
        AppConstants.errorSnackBar(msg: "Invalid Credentials");
      }
    } catch (e) {
      Get.back();
      AppConstants.errorSnackBar(msg: "Invalid Credentials");
      isLoading(false);
    } finally {
      if (AppConstants.sharedPreference.read("key") == null) {
        Get.back();
        AppConstants.errorSnackBar(msg: "Invalid Credentials");
        isLoading(false);
      }
    }
    return false;
  }

  void refreshData(String? code, String? name) {
    //print(code! + name!);
    AppConstants.sharedPreference.write("selectedUserName", name);
    AppConstants.sharedPreference.write("selectedUserCode", code);
  }
}

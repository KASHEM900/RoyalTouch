import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/server_response.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/login/login_page.dart';
//import 'package:royal_next_app/ui/dashboard/home_screen.dart';
//import 'package:royal_next_app/ui/sign_in_screen.dart';

class PasswordController extends GetxController {
  var isLoading = false.obs;
  var serverResponse = ServerResponse(message: '', success: false).obs;

  ServerResponse get response {
    return serverResponse.value;
  }

  //For backup
  void setNewPassword2(String phoneNo, String pass, String key) async {
    //print(pass);
    try {
      isLoading(true);
      var serverResponse =
          await RemoteService.setNewPassword(phoneNo, pass, key);

      this.serverResponse.value = serverResponse!;
      Get.snackbar("Success", "Password Changed Successfully.",
          colorText: Colors.red, backgroundColor: Colors.blue[300]);

      //Get.offAll(const HomePage());
      //Navigator.push(
      //Get.context!,
      //MaterialPageRoute(
      //builder: (BuildContext context) => const HomePage(),
      //),
      //);
    } finally {
      isLoading(false);
    }
  }

  void setNewPassword(String phoneNo, String pass, String key) async {
    try {
      isLoading(true);

      final serverResponse =
          await RemoteService.setNewPassword(phoneNo, pass, key);

      if (serverResponse != null && serverResponse.success == true) {
        // save response if needed
        this.serverResponse.value = serverResponse;

        // Success message
        Get.snackbar(
          'Success',
          serverResponse.message ?? 'Password changed successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        // Navigate to Login page using named route
        Get.offAllNamed('/');
      } else {
        // API responded but not success
        Get.snackbar(
          'Failed',
          serverResponse?.message ?? 'Password change failed',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      // Exception / Network error
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading(false);
    }
  }

  void setChangedPassword(String phoneNo, String pass, String key) async {
    try {
      isLoading(true);

      final serverResponse =
          await RemoteService.setNewPasswordFromChangePassword(
        phoneNo,
        pass,
        key,
      );

      if (serverResponse != null && serverResponse.success == true) {
        this.serverResponse.value = serverResponse;

        Get.snackbar(
          "Success",
          serverResponse.message,
          colorText: Colors.white,
          backgroundColor: Colors.green,
          snackPosition: SnackPosition.BOTTOM,
        );

        // Password successfully changed
        //Get.offAll(() => const LoginPage());
        Get.offAllNamed('/');
      } else {
        Get.snackbar(
          "Failed",
          serverResponse?.message ?? "Password change failed.",
          colorText: Colors.white,
          backgroundColor: Colors.red,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      print("setChangedPassword Error: $e");

      Get.snackbar(
        "Error",
        "Something went wrong. Please try again.",
        colorText: Colors.white,
        backgroundColor: Colors.red,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading(false);
    }
  }

//Old use
  void setChangedPasswordOld(String phoneNo, String pass, String key) async {
    //print("REG PASS");
    try {
      isLoading(true);
      var serverResponse = await RemoteService.setNewPasswordFromChangePassword(
          phoneNo, pass, key);

      this.serverResponse.value = serverResponse!;
      Get.snackbar("Success", "Password Changed Successfully.",
          colorText: Colors.red, backgroundColor: Colors.blue[300]);
      //Get.offAll(const HomePage());
    } finally {
      isLoading(false);
    }
  }
}

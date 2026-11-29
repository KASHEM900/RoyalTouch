import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/model/otp_response.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/otp_verification_screen.dart';
import 'package:royal_next_app/widgets/items/password_create_screen.dart';

class OtpController extends GetxController {
  var isLoading = false.obs;
  var response = OtpResponse(message: '', key: '', otp: '').obs;

  final GlobalKey<FormState> otpFormKey = GlobalKey<FormState>();

  late TextEditingController otpTextController;
  var otpText = "";

  @override
  void onInit() {
    super.onInit();
    otpTextController = TextEditingController();
  }

  OtpResponse get otp {
    return response.value;
  }

  void fetchOtp(String mobileNo, String title, String getway) async {
    //print("OTP");
    try {
      isLoading(true);
      OtpResponse? otpValue;
      //print("title: " + title);
      switch (title) {
        case AppConstants.registrationTitle:
          {
            otpValue =
                await RemoteService.fetchOtpRegistration(mobileNo, getway);
          }
          break;
        case AppConstants.resetPasswordTitle:
          {
            //print("Mobile: " + mobileNo);
            otpValue = await RemoteService.fetchOtpPasswordReset(mobileNo);
          }
          break;
        case AppConstants.changePasswordTitle:
          {
            otpValue = await RemoteService.fetchOtpPasswordChange(mobileNo);
          }
          break;
      }

      if (otpValue != null) {
        final validOtpValue = otpValue;
        response.value = validOtpValue;

        Navigator.push(
            Get.context!,
            MaterialPageRoute(
                builder: (context) => OtpVerificationScreen(
                    mobileNo, validOtpValue.otp, validOtpValue.key, title)));
      }
    } finally {
      isLoading(false);
    }
  }

  validateOtp(String otp) {
    if (otp.isEmpty) {
      return "Otp can not be empty";
    }
    return null;
  }

  checkOtp(String mobileNo, String otpText, String otpKey, String title) {
    final isValid = otpFormKey.currentState?.validate();
    if (!isValid!) {
      return;
    }
    otpFormKey.currentState!.save();

    if (otpTextController.text == otpText) {
      Get.to(PasswordCreateScreen(
        serverKey: otpKey,
        password: otpTextController.text,
        title: title,
        mobileNo: mobileNo,
      ));
      otpTextController.clear();
    } else {
      Get.snackbar(
        "Message",
        "Invalid OTP",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: Text(
          "Error",
          style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.error,
              fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          "Invalid OTP",
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
    }

    //fetchOtp(mobileNo);
  }

  @override
  void onClose() {
    otpTextController.clear();
    otpTextController.dispose();
  }
}

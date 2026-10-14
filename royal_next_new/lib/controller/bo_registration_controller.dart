import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_registration_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class BORegistrationController extends GetxController {
  var isLoading = false.obs;
  var registrationSuccess = false.obs;
  var errorMessage = ''.obs;
  var otp = ''.obs;

  Future<void> registerBO(BORegistration registration) async {
    isLoading.value = true;
    errorMessage.value = '';
    registrationSuccess.value = false;
    try {
      var response = await RemoteService.registerBO(registration);
      if (response?.success == true) {
        registrationSuccess.value = true;
        otp.value = response?.otp ?? '';
      } else {
        errorMessage.value = response?.message ?? 'Registration failed!';
      }
    } catch (e) {
      errorMessage.value = 'Error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }
}

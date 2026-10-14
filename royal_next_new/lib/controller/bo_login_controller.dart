import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BOLoginController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var loginSuccess = false.obs;
  var successMessage = ''.obs;
  var trackingNo = ''.obs;
  var branches = [].obs;
  var branchname = ''.obs;
  var toC = ''.obs;
  var refarralCode = ''.obs;
  var Mobile = ''.obs;
  var amount = ''.obs;

  Future<void> login(String TrackingNo, String Password) async {
    isLoading.value = true;
    errorMessage.value = '';
    loginSuccess.value = false;
    try {
      final response = await RemoteService.boLogin(TrackingNo, Password);
      //print("message: \\${response}");

      //if (response != null && response['success'] == false) {
      //errorMessage.value = response['message'] ??
      // 'A new version is available. Please update your app to continue.';
      //return;
      //}
      if (response != null &&
          response['error'] ==
              'Your Online BO Application is already approved.') {
        errorMessage.value = 'Your Online BO Application is already approved.';
        isLoading.value = false;
        return;
      }
      if (response != null && response['success'] == 'Credential Matched') {
        loginSuccess.value = true;
        successMessage.value = response['success'] ?? '';
        trackingNo.value = response['trackingNo'] ?? '';
        branches.value = response['branches'] ?? [];
        branchname.value = response['branchname'] ?? '';
        toC.value = response['toC'] ?? '';
        refarralCode.value = response['refarralCode'] ?? '';
        Mobile.value = response['mobile'] ?? '';
        amount.value = response['amount'] ?? '';

        AppConstants.sharedPreference.write("trackingNo", trackingNo.value);
        AppConstants.sharedPreference.write("mobile", Mobile.value);
        AppConstants.sharedPreference.write("amount", amount.value);
      } else {
        errorMessage.value = 'Login failed!';
      }
    } catch (e) {
      errorMessage.value = 'Error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveTrackingNo(String trackingNo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('trackingNo', trackingNo);
  }

  Future<String?> getTrackingNo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('trackingNo');
  }
}

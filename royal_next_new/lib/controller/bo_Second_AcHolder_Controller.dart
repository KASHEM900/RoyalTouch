import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_Second_AcHolder_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class BOSecondAcHolderController extends GetxController {
  var isLoading = false.obs;
  var success = false.obs;
  var errorMessage = ''.obs;

  Future<void> submit(BOSecondAccHolder data) async {
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    final response = await RemoteService.submitSecondAccountHolderInfo(data);
    if (response != null && response['success'] == true) {
      success.value = true;
    } else {
      errorMessage.value = response?['message'] ?? 'Submission failed';
    }
    isLoading.value = false;
  }
}

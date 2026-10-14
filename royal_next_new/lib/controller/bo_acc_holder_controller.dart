import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_acHolder_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class BOAccHolderController extends GetxController {
  var isLoading = false.obs;
  var success = false.obs;
  var errorMessage = ''.obs;

  Future<void> submit(BOAccHolder data) async {
    print(data);
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    final response = await RemoteService.submitAccountHolderInfo(data);
    if (response != null && response['success'] == true) {
      success.value = true;
    } else {
      errorMessage.value = response?['message'] ?? 'Submission failed';
    }
    isLoading.value = false;
  }
}

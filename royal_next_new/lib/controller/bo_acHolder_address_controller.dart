import 'package:royal_next_app/model/bo_acHolder_address_model.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/bo_ac_Holder_bank.dart';

class BOAcHolderAddressController extends GetxController {
  var isLoading = false.obs;
  var success = false.obs;
  var errorMessage = ''.obs;

  Future<void> submitAndNavigate(BOAccHolderAddress data) async {
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    final response = await RemoteService.submitAccountHolderAddress(data);
    if (response != null && response['success'] == true) {
      success.value = true;
      // Extract banks list and navigate
      final banks = (response['banks'] as List?)
              ?.map((b) => b['bankname'] as String)
              .toList() ??
          [];
      Get.to(() => BOAcHolderBankPage(trackingNo: data.TRACKINGNO),
          arguments: {'bankList': banks});
    } else {
      errorMessage.value = response?['message'] ?? 'Submission failed';
    }
    isLoading.value = false;
  }
}

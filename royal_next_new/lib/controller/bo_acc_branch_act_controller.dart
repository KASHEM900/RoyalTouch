import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_Acc_branch_AcT_model.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:flutter/material.dart';

class BOAccBranchACTController extends GetxController {
  var isLoading = false.obs;
  var success = false.obs;
  var errorMessage = ''.obs;
  var responseData = Rxn<Map<String, dynamic>>();

  Future<void> submitBranchType(BOAccBranchACT data) async {
    // Validate required fields before submission
    if (data.TRACKINGNO.isEmpty ||
        data.ToC.isEmpty ||
        data.DesireBranch.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields.',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    responseData.value = null;
    try {
      final response = await RemoteService.boAccountHolderBranchTypeAC(data);
      if (response != null && response['success'] == true) {
        success.value = true;
        responseData.value = response;
        Get.snackbar('Success', 'Data saved successfully!',
            backgroundColor: Colors.green, colorText: Colors.white);
      } else if (response != null &&
          response['message'] == 'Submission Field') {
        Get.snackbar('Error', 'Please fill all required fields.',
            backgroundColor: Colors.red, colorText: Colors.white);
      } else if (response != null && response['message'] != null) {
        Get.snackbar('Error', response['message'],
            backgroundColor: Colors.red, colorText: Colors.white);
      } else {
        Get.snackbar('Error', 'Submission failed.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      errorMessage.value = 'Network error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }
}

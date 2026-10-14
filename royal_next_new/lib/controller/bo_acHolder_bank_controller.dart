import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_acHolder_bank_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class BOAcHolderBankController extends GetxController {
  var isLoading = false.obs;
  var success = false.obs;
  var errorMessage = ''.obs;

  var bankList = <String>[].obs;
  var districtList = <String>[].obs;
  var branchList = <String>[].obs;
  var routingList = <String>[].obs;

  var isDistrictLoading = false.obs;
  var isBranchLoading = false.obs;
  var isRoutingLoading = false.obs;

  void setBankList(List<String> banks) {
    banks.sort(
        (a, b) => a.toLowerCase().compareTo(b.toLowerCase())); // sort in place
    bankList.value = banks; // then assign
  }

  Future<void> fetchBankList() async {
    isLoading.value = true;
    try {
      final banks = await RemoteService.fetchBankList();
      print(banks);
      if (banks.isNotEmpty) {
        banks.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        bankList.value = banks;
      } else {
        bankList.value = [];
      }
    } catch (e) {
      bankList.value = [];
      debugPrint('Error fetching bank list: ' + e.toString());
    }
    isLoading.value = false;
  }

  Future<void> fetchDistrictList(String bankName) async {
    isDistrictLoading.value = true;
    final result = await RemoteService.fetchBankDistrictList(bankName);

    if (result.isNotEmpty) {
      result.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    }

    districtList.value = result;
    isDistrictLoading.value = false;
  }

  Future<void> fetchBranchList(String bankName, String districtName) async {
    isBranchLoading.value = true;
    final result =
        await RemoteService.fetchBankBranchList(bankName, districtName);
    if (result.isNotEmpty) {
      result.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    }

    branchList.value = result;
    isBranchLoading.value = false;
  }

  Future<void> fetchRoutingList(
      String bankName, String districtName, String branchName) async {
    isRoutingLoading.value = true;
    final result = await RemoteService.fetchBankRoutingList(
        bankName, districtName, branchName);
    routingList.value = result;
    isRoutingLoading.value = false;
  }

  Future<void> submit(BOAcHolderBankModel data) async {
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    final response = await RemoteService.submitAccountHolderBank(data);
    if (response != null && response['success'] == true) {
      success.value = true;
    } else {
      errorMessage.value = response?['message'] ?? 'Submission failed';
    }
    isLoading.value = false;
  }
}

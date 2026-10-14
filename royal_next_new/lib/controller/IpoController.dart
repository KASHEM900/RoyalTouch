import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/applied_ipo_model.dart';
import 'package:royal_next_app/model/ipo_detail_model.dart';
import 'package:royal_next_app/model/ipo_genie_status_model.dart';
import 'package:royal_next_app/model/ipo_list_model.dart';
import 'package:royal_next_app/model/ledger_bal_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class IpoController extends GetxController {
  var isGenieSuccess = false.obs;

  var finalPrice = 0.obs;
  var finaLot = 0.obs;

  updatePrice(int price) {
    finalPrice.value = price;
  }

  updateLot(int price) {
    finaLot.value = (finalPrice / price).toInt();
  }

  /// Ipo List
  var ledgerBal = LedgerBalModel(ledgerBalance: 0).obs;
  var ledgerLoading = false.obs;

  void fetchLedgerBal() async {
    try {
      ledgerLoading(true);
      var value = await RemoteService.fetchLedgerBalance();
      ledgerBal.value = value!;
    } finally {
      ledgerLoading(false);
    }
  }

  /// Ipo List
  var isIpoListLoading = true.obs;
  var ipoList = <IpoListModel>[].obs;

  void fetchIpoList() async {
    try {
      isIpoListLoading(true);
      var value = await RemoteService.fetchIpoList();
      if (value != null) {
        ipoList.assignAll(value);
      }
    } finally {
      isIpoListLoading(false);
    }
  }

  @override
  void onInit() {
    fetchIpoList();
    super.onInit();
  }

  /// Ipo details
  var isIpoDetailLoading = true.obs;
  var ipoDetails = <IpoDetailModel>[].obs;

  void fetchIpoDetail(String name) async {
    try {
      isIpoDetailLoading(true);
      var value = await RemoteService.fetchIpoDetail(name);
      if (value != null) {
        ipoDetails.assignAll(value);
      }
    } finally {
      isIpoDetailLoading(false);
    }
  }

  ///Ipo Genie
  var isLoading = true.obs;
  var ipoGenieStatus = GenieStatusModel(activeStatus: false).obs;

  GenieStatusModel get genieStatus {
    return ipoGenieStatus.value;
  }

  void fetchIpoGenieStatus() async {
    try {
      isLoading(true);
      var status = await RemoteService.fetchIpoGenieStatus();
      ipoGenieStatus.value = status!;
    } finally {
      isLoading(false);
    }
  }

  /// Applied IPO
  var isIpoLoading = true.obs;
  var appliedIpoList = <AppliedIpoModel>[].obs;

  List<AppliedIpoModel> get appliedIpoInfo {
    return appliedIpoList.value;
  }

  void fetchAppliedIpo() async {
    try {
      isIpoLoading(true);
      var appliedIpo = await RemoteService.fetchAppliedIpo();
      if (appliedIpo != null) {
        appliedIpoList.assignAll(appliedIpo);
      }
      //appliedIpoList.assignAll(value as Iterable<AppliedIpoModel>);
    } finally {
      isIpoLoading(false);
    }
  }

  ///Apply Ipo Genie
  var isLoadingGenie = true.obs;

  void applyIpoGenie() async {
    try {
      isLoadingGenie(true);
      //var status = await RemoteService.applyIpoGenie();
      isGenieSuccess(true);
      Get.snackbar(
        "Success",
        "Congratulations! IPO Genie is successfully activated",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: const Text(
          "Success",
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          "Congratulations! IPO Genie is successfully activated",
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
    } finally {
      isLoadingGenie(false);
    }
  }

  ///Apply Ipo Online
  var isOnlineIpoLoading = true.obs;

  void applyOnlineIpo(
      String ipoName, String ledgerBal, String amount, bool isBulk) async {
    try {
      isOnlineIpoLoading(true);
      var status = await RemoteService.applyIpo(ipoName, ledgerBal, amount);
      if (status != null) {
        isGenieSuccess(true);
        if (!isBulk) {
          Get.back();
        }
        Get.snackbar(
          "Success",
          status.message,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Theme.of(Get.context!).colorScheme.background,
          colorText: Theme.of(Get.context!).colorScheme.error,
          duration: const Duration(seconds: 5),
          margin: const EdgeInsets.all(4),
          titleText: const Text(
            "Success",
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
          ),
          messageText: Text(
            status.message,
            style:
                TextStyle(color: Colors.blue[200], fontWeight: FontWeight.w600),
          ),
        );
      }
    } finally {
      isOnlineIpoLoading(false);
    }
  }
}

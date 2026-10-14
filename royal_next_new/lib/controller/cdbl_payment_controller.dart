import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/constants/payment_enum.dart';
import 'package:royal_next_app/model/cbbl_payment.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/shared/paymenr_page.dart';
import 'package:royal_next_app/utils/util.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:uuid/uuid.dart';

class CdblPaymentController extends GetxController {
  var isLoading = false.obs;
  var paymentList = <CdblPayment>[].obs;

  /* @override
  void onInit() {
    fetchPaymentInfo();
    super.onInit();
  }*/

  List<CdblPayment> get paymentInfo {
    return List<CdblPayment>.from(paymentList);
  }

  void fetchPaymentInfo() async {
    try {
      isLoading(true);
      var payments = await RemoteService.fetchCdblPaymentInfo();
      //print(payments);
      paymentList.assignAll(payments!);
    } finally {
      isLoading(false);
    }
  }

  var isCdblBulkLoading = false.obs;
  var cdbBulkUserList = <UserCodes>[].obs;
  var hasFetchedCdblBulk = false.obs;

  void fetchCdblBulkReceive() async {
    try {
      isCdblBulkLoading(true);
      print(
          '[CdblPaymentController] fetchCdblBulkReceive: calling RemoteService');
      var userList = await RemoteService.fetchCdblBulkReceive();
      print('[CdblPaymentController] fetchCdblBulkReceive: response -> ' +
          (userList?.toString() ?? 'null'));
      if (userList != null && userList.isNotEmpty) {
        cdbBulkUserList.assignAll(userList);
        AppConstants.sharedPreference
            .write("bulkUserCodes", userCodesToJson(userList));
      } else {
        // ensure observable is cleared when no data

        cdbBulkUserList.clear();
        print(
            '[CdblPaymentController] fetchCdblBulkReceive: no users returned');
      }
    } catch (e, st) {
      // Log full error and stack trace so we can inspect failures
      print('[CdblPaymentController] fetchCdblBulkReceive: error -> $e');
      print(st);
      cdbBulkUserList.clear();
    } finally {
      isCdblBulkLoading(false);
      // mark that we've attempted fetch so UI won't repeatedly call it
      hasFetchedCdblBulk(true);
      print(
          '[CdblPaymentController] fetchCdblBulkReceive: finished, isCdblBulkLoading=${isCdblBulkLoading.value}, hasFetched=${hasFetchedCdblBulk.value}');
    }
  }

  var applyLoading = false.obs;

  void applyCdblBulkReceive(String amount) async {
    print("Insert CDBL");
    try {
      applyLoading(true);
      Get.dialog(
          Center(
              child: CustomCircularProgressIndicator(
            logo: Image.asset('assets/logo/icon.png'),
            strokeWidth: 4.0,
            color1: Colors.blue,
            color2: Colors.red,
          )),
          barrierDismissible: false);
      var response = await RemoteService.applyCdblBulkReceive();
      if (response != null) {
        final mrNo = response.mrNo;
        print('[CdblPaymentController] mr_no -> $mrNo');
        AppConstants.sharedPreference.write("MrNo", mrNo);
      } else {
        Get.snackbar(
          'Error',
          'Failed to get MR No. Please try again.',
        );
      }
    } finally {
      Get.back();
      var ip = await MyUtil().getPublicIP();
      applyLoading(false);
      Get.to(() => PaymentPage(
          amount: amount,
          paymentEnum: PaymentEnum.cdblPayment,
          ip: ip!,
          transactionId: const Uuid().v1()));
    }
  }

  Future<bool> insertToDb(
      {int maxAttempts = 5,
      Duration retryDelay = const Duration(seconds: 2)}) async {
    int attempt = 0;
    while (attempt < maxAttempts) {
      attempt++;
      try {
        if (kDebugMode)
          print('[CdblPaymentController] insertToDb: attempt $attempt');
        final res = await RemoteService.insertToDb();
        if (res != null && res.success) {
          Get.snackbar('Success', res.message,
              snackPosition: SnackPosition.BOTTOM);
          return true;
        }
      } catch (e) {
        if (kDebugMode) print('[CdblPaymentController] insertToDb error -> $e');
      }

      // If not successful and more attempts remain, wait then retry
      if (attempt < maxAttempts) {
        await Future.delayed(retryDelay);
      }
    }

    // final failure
    Get.snackbar(
        'Error', 'Failed to update transaction after $maxAttempts attempts',
        snackPosition: SnackPosition.BOTTOM);
    return false;
  }
}

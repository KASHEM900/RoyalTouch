import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/eft_status_model.dart';
import 'package:royal_next_app/model/error_response.dart';
import 'package:royal_next_app/network/remote_service.dart';

class EftStatusController extends GetxController {
  var isLoading = true.obs;
  var eftStatusResponse =
      EftStatusModel(eftSumittedRequisitions: [], eftApprovedRequisitions: [])
          .obs;

  EftStatusModel get status {
    return eftStatusResponse.value;
  }

  void fetchEftStatus() async {
    try {
      isLoading(true);
      var info = await RemoteService.fetchEftStatus();
      if (info != null) {
        eftStatusResponse.value = info;
      }
    } catch (e) {
      //print(e);
    } finally {
      isLoading(false);
      update();
    }
  }

  var isSubmitting = true.obs;
  var eftSubmitRes = ErrorResponse(message: '').obs;

  ErrorResponse get response {
    return eftSubmitRes.value;
  }

  void submitEft(String amount, String aCode) async {
    try {
      isSubmitting(true);
      var info = await RemoteService.submitEft(amount, aCode);
      print("API Response: $info");
      if (info == null) {
        _showEftMessage(
          title: 'Request failed',
          message: 'We could not submit your request. Please try again.',
          isError: true,
        );
        return;
      }
      eftSubmitRes.value = info;
      if (response.message != "") {
        _showEftMessage(
          title: 'Request not completed',
          message: response.message,
          isError: true,
        );
      } else {
        _showEftMessage(
          title: 'Request submitted',
          message: 'Your withdrawal request has been submitted successfully.',
          isError: false,
        );
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      _showEftMessage(
        title: 'Request failed',
        message: 'We could not submit your request. Please try again.',
        isError: true,
      );
    } finally {
      isSubmitting(false);
    }
  }

  void _showEftMessage({
    required String title,
    required String message,
    required bool isError,
  }) {
    final isDark = Get.isDarkMode;
    final backgroundColor = isError
        ? (isDark ? const Color(0xFF4C1D24) : const Color(0xFFFFE8E8))
        : (isDark ? const Color(0xFF123B32) : const Color(0xFFE6F6EF));
    final foregroundColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: foregroundColor,
      duration: const Duration(seconds: 5),
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      icon: Icon(
        isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
        color: isError ? const Color(0xFFC62828) : const Color(0xFF17834A),
      ),
      titleText: Text(
        title,
        style: TextStyle(
          color: foregroundColor,
          fontWeight: FontWeight.w700,
        ),
      ),
      messageText: Text(
        message,
        style: TextStyle(color: foregroundColor, height: 1.35),
      ),
    );
  }
}

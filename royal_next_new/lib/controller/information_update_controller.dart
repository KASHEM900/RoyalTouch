import 'dart:io';
import 'dart:async';

import 'package:get/get.dart';
import 'package:royal_next_app/model/nominee_update_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class UpdateRequestCheckState {
  const UpdateRequestCheckState({
    required this.clientCode,
    required this.isLoading,
    required this.isSuccessful,
    required this.exists,
    required this.canUpdate,
    required this.message,
  });

  final String clientCode;
  final bool isLoading;
  final bool isSuccessful;
  final bool exists;
  final bool canUpdate;
  final String message;
}

class InformationUpdateController extends GetxController {
  final updateRequestChecks = <String, UpdateRequestCheckState>{}.obs;
  final isLoading = false.obs;
  final otpRequested = false.obs;
  final requestSubmitted = false.obs;
  final errorMessage = ''.obs;
  final statusMessage = ''.obs;
  final bankIsLoading = false.obs;
  final bankOtpRequested = false.obs;
  final bankRequestSubmitted = false.obs;
  final bankErrorMessage = ''.obs;
  final bankStatusMessage = ''.obs;
  final mobileIsLoading = false.obs;
  final mobileOtpRequested = false.obs;
  final mobileRequestSubmitted = false.obs;
  final mobileErrorMessage = ''.obs;
  final mobileStatusMessage = ''.obs;
  final emailIsLoading = false.obs;
  final emailOtpRequested = false.obs;
  final emailRequestSubmitted = false.obs;
  final emailErrorMessage = ''.obs;
  final emailStatusMessage = ''.obs;
  final etinIsLoading = false.obs;
  final etinOtpRequested = false.obs;
  final etinRequestSubmitted = false.obs;
  final etinErrorMessage = ''.obs;
  final etinStatusMessage = ''.obs;
  final nomineeIsLoading = false.obs;
  final nomineeOtpRequested = false.obs;
  final nomineeRequestSubmitted = false.obs;
  final nomineeErrorMessage = ''.obs;
  final nomineeStatusMessage = ''.obs;

  bool canSubmitUpdateRequest({
    required String clientCode,
    required String section,
  }) {
    final check = updateRequestChecks[section];
    return check != null &&
        check.clientCode == clientCode &&
        !check.isLoading &&
        check.isSuccessful &&
        check.canUpdate &&
        !check.exists;
  }

  void checkUpdateRequest({
    required String clientCode,
    required String section,
  }) {
    final normalizedClientCode = clientCode.trim();
    if (normalizedClientCode.isEmpty) {
      updateRequestChecks[section] = UpdateRequestCheckState(
        clientCode: normalizedClientCode,
        isLoading: false,
        isSuccessful: false,
        exists: false,
        canUpdate: false,
        message: 'Select a trading account to check update availability.',
      );
      return;
    }

    final currentCheck = updateRequestChecks[section];
    if (currentCheck?.clientCode == normalizedClientCode &&
        currentCheck?.isLoading == true) {
      return;
    }

    updateRequestChecks[section] = UpdateRequestCheckState(
      clientCode: normalizedClientCode,
      isLoading: true,
      isSuccessful: false,
      exists: false,
      canUpdate: false,
      message: 'Checking for an existing $section update request...',
    );
    unawaited(_loadUpdateRequestCheck(
      clientCode: normalizedClientCode,
      section: section,
    ));
  }

  Future<void> _loadUpdateRequestCheck({
    required String clientCode,
    required String section,
  }) async {
    try {
      final response = await RemoteService.checkClientUpdateRequest(
        clientCode: clientCode,
        section: section,
      );
      updateRequestChecks[section] = UpdateRequestCheckState(
        clientCode: clientCode,
        isLoading: false,
        isSuccessful: response.success,
        exists: response.exists,
        canUpdate: response.canUpdate,
        message: response.message,
      );
    } on HttpException catch (error) {
      _setUpdateCheckFailure(clientCode, section, error.message);
    } catch (error) {
      _setUpdateCheckFailure(
        clientCode,
        section,
        'Unable to check update availability. Please try again. ($error)',
      );
    }
  }

  void _setUpdateCheckFailure(
    String clientCode,
    String section,
    String message,
  ) {
    updateRequestChecks[section] = UpdateRequestCheckState(
      clientCode: clientCode,
      isLoading: false,
      isSuccessful: false,
      exists: false,
      canUpdate: false,
      message: message,
    );
  }

  Future<bool> requestAddressOTP({
    required String clientCode,
    required String country,
    required String state,
    required String city,
    required String zipCode,
    required String address,
    required String imagePath,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    statusMessage.value = '';
    otpRequested.value = false;
    requestSubmitted.value = false;

    try {
      final response = await RemoteService.accountHolderAddressGetOTP(
        clientCode: clientCode,
        country: country,
        state: state,
        city: city,
        zipCode: zipCode,
        address: address,
        imagePath: imagePath,
      );
      if (response?.success == true) {
        otpRequested.value = true;
        statusMessage.value =
            response?.message ?? 'OTP sent successfully by SMS and Email.';
        return true;
      }
      errorMessage.value = response?.message ?? 'Unable to send the OTP.';
      return false;
    } on HttpException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyAddressOTP({
    required String clientCode,
    required String otp,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    statusMessage.value = '';

    try {
      final response = await RemoteService.accountHolderAddressVerifyOTP(
        clientCode: clientCode,
        otp: otp,
      );
      if (response?.success == true) {
        requestSubmitted.value = true;
        statusMessage.value = response?.message ??
            'Address change request successfully submitted.';
        return true;
      }
      errorMessage.value = response?.message ?? 'OTP verification failed.';
      return false;
    } on HttpException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Unable to verify OTP. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> requestBankOTP({
    required String clientCode,
    required String bankName,
    required String district,
    required String branchName,
    required String accountNumber,
    required String routingNumber,
    required String imagePath,
  }) async {
    bankIsLoading.value = true;
    bankErrorMessage.value = '';
    bankStatusMessage.value = '';
    bankOtpRequested.value = false;
    bankRequestSubmitted.value = false;

    try {
      final response = await RemoteService.accountHolderBankGetOTP(
        clientCode: clientCode,
        bankName: bankName,
        district: district,
        branchName: branchName,
        accountNumber: accountNumber,
        routingNumber: routingNumber,
        imagePath: imagePath,
      );
      if (response?.success == true) {
        bankOtpRequested.value = true;
        bankStatusMessage.value =
            response?.message ?? 'OTP sent successfully by SMS and Email.';
        return true;
      }
      bankErrorMessage.value = response?.message ?? 'Unable to send the OTP.';
      return false;
    } on HttpException catch (error) {
      bankErrorMessage.value = error.message;
      return false;
    } catch (_) {
      bankErrorMessage.value = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      bankIsLoading.value = false;
    }
  }

  Future<bool> verifyBankOTP({
    required String clientCode,
    required String otp,
  }) async {
    bankIsLoading.value = true;
    bankErrorMessage.value = '';
    bankStatusMessage.value = '';

    try {
      final response = await RemoteService.accountHolderBankVerifyOTP(
        clientCode: clientCode,
        otp: otp,
      );
      if (response?.success == true) {
        bankRequestSubmitted.value = true;
        bankStatusMessage.value =
            response?.message ?? 'Bank change request successfully submitted.';
        return true;
      }
      bankErrorMessage.value = response?.message ?? 'OTP verification failed.';
      return false;
    } on HttpException catch (error) {
      bankErrorMessage.value = error.message;
      return false;
    } catch (_) {
      bankErrorMessage.value = 'Unable to verify OTP. Please try again.';
      return false;
    } finally {
      bankIsLoading.value = false;
    }
  }

  Future<bool> requestMobileOTP({
    required String clientCode,
    required String newMobile,
    required String confirmMobile,
  }) async {
    mobileIsLoading.value = true;
    mobileErrorMessage.value = '';
    mobileStatusMessage.value = '';
    mobileOtpRequested.value = false;
    mobileRequestSubmitted.value = false;

    try {
      final response = await RemoteService.accountHolderMobileGetOTP(
        clientCode: clientCode,
        newMobile: newMobile,
        confirmMobile: confirmMobile,
      );
      if (response?.success == true) {
        mobileOtpRequested.value = true;
        mobileStatusMessage.value =
            response?.message ?? 'OTP sent successfully by SMS and Email.';
        return true;
      }
      mobileErrorMessage.value = response?.message ?? 'Unable to send the OTP.';
      return false;
    } on HttpException catch (error) {
      mobileErrorMessage.value = error.message;
      return false;
    } catch (_) {
      mobileErrorMessage.value = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      mobileIsLoading.value = false;
    }
  }

  Future<bool> verifyMobileOTP({
    required String clientCode,
    required String otp,
  }) async {
    mobileIsLoading.value = true;
    mobileErrorMessage.value = '';
    mobileStatusMessage.value = '';

    try {
      final response = await RemoteService.accountHolderMobileVerifyOTP(
        clientCode: clientCode,
        otp: otp,
      );
      if (response?.success == true) {
        mobileRequestSubmitted.value = true;
        mobileStatusMessage.value = response?.message ??
            'Mobile change request successfully submitted.';
        return true;
      }
      mobileErrorMessage.value =
          response?.message ?? 'OTP verification failed.';
      return false;
    } on HttpException catch (error) {
      mobileErrorMessage.value = error.message;
      return false;
    } catch (_) {
      mobileErrorMessage.value = 'Unable to verify OTP. Please try again.';
      return false;
    } finally {
      mobileIsLoading.value = false;
    }
  }

  Future<bool> requestEmailOTP({
    required String clientCode,
    required String oldEmail,
    required String newEmail,
    required String confirmEmail,
  }) async {
    emailIsLoading.value = true;
    emailErrorMessage.value = '';
    emailStatusMessage.value = '';
    emailOtpRequested.value = false;
    emailRequestSubmitted.value = false;

    try {
      final response = await RemoteService.accountHolderEmailGetOTP(
        clientCode: clientCode,
        oldEmail: oldEmail,
        newEmail: newEmail,
        confirmEmail: confirmEmail,
      );
      if (response?.success == true) {
        emailOtpRequested.value = true;
        emailStatusMessage.value =
            response?.message ?? 'OTP sent successfully by SMS and Email.';
        return true;
      }
      emailErrorMessage.value = response?.message ?? 'Unable to send the OTP.';
      return false;
    } on HttpException catch (error) {
      emailErrorMessage.value = error.message;
      return false;
    } catch (_) {
      emailErrorMessage.value = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      emailIsLoading.value = false;
    }
  }

  Future<bool> verifyEmailOTP({
    required String clientCode,
    required String otp,
  }) async {
    emailIsLoading.value = true;
    emailErrorMessage.value = '';
    emailStatusMessage.value = '';

    try {
      final response = await RemoteService.accountHolderEmailVerifyOTP(
        clientCode: clientCode,
        otp: otp,
      );
      if (response?.success == true) {
        emailRequestSubmitted.value = true;
        emailStatusMessage.value =
            response?.message ?? 'Email change request successfully submitted.';
        return true;
      }
      emailErrorMessage.value = response?.message ?? 'OTP verification failed.';
      return false;
    } on HttpException catch (error) {
      emailErrorMessage.value = error.message;
      return false;
    } catch (_) {
      emailErrorMessage.value = 'Unable to verify OTP. Please try again.';
      return false;
    } finally {
      emailIsLoading.value = false;
    }
  }

  Future<bool> requestETINOTP({
    required String clientCode,
    required String newTIN,
    required String confirmTIN,
    required String imagePath,
  }) async {
    etinIsLoading.value = true;
    etinErrorMessage.value = '';
    etinStatusMessage.value = '';
    etinOtpRequested.value = false;
    etinRequestSubmitted.value = false;

    try {
      final response = await RemoteService.accountHolderETINGetOTP(
        clientCode: clientCode,
        newTIN: newTIN,
        confirmTIN: confirmTIN,
        imagePath: imagePath,
      );
      if (response?.success == true) {
        etinOtpRequested.value = true;
        etinStatusMessage.value =
            response?.message ?? 'OTP sent successfully by SMS and Email.';
        return true;
      }
      etinErrorMessage.value = response?.message ?? 'Unable to send the OTP.';
      return false;
    } on HttpException catch (error) {
      etinErrorMessage.value = error.message;
      return false;
    } catch (_) {
      etinErrorMessage.value = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      etinIsLoading.value = false;
    }
  }

  Future<bool> verifyETINOTP({
    required String clientCode,
    required String otp,
  }) async {
    etinIsLoading.value = true;
    etinErrorMessage.value = '';
    etinStatusMessage.value = '';

    try {
      final response = await RemoteService.accountHolderETINVerifyOTP(
        clientCode: clientCode,
        otp: otp,
      );
      if (response?.success == true) {
        etinRequestSubmitted.value = true;
        etinStatusMessage.value =
            response?.message ?? 'E-TIN change request successfully submitted.';
        return true;
      }
      etinErrorMessage.value = response?.message ?? 'OTP verification failed.';
      return false;
    } on HttpException catch (error) {
      etinErrorMessage.value = error.message;
      return false;
    } catch (_) {
      etinErrorMessage.value = 'Unable to verify OTP. Please try again.';
      return false;
    } finally {
      etinIsLoading.value = false;
    }
  }

  Future<bool> requestNomineeOTP({
    required String clientCode,
    required List<NomineeUpdateData> nominees,
  }) async {
    nomineeIsLoading.value = true;
    nomineeErrorMessage.value = '';
    nomineeStatusMessage.value = '';
    nomineeOtpRequested.value = false;
    nomineeRequestSubmitted.value = false;

    try {
      final response = await RemoteService.accountHolderNomineeGetOTP(
        clientCode: clientCode,
        nominees: nominees,
      );
      if (response?.success == true) {
        nomineeOtpRequested.value = true;
        nomineeStatusMessage.value =
            response?.message ?? 'OTP sent successfully by SMS and Email.';
        return true;
      }
      nomineeErrorMessage.value =
          response?.message ?? 'Unable to send the OTP.';
      return false;
    } on HttpException catch (error) {
      nomineeErrorMessage.value = error.message;
      return false;
    } catch (_) {
      nomineeErrorMessage.value = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      nomineeIsLoading.value = false;
    }
  }

  Future<bool> verifyNomineeOTP({
    required String clientCode,
    required String otp,
  }) async {
    nomineeIsLoading.value = true;
    nomineeErrorMessage.value = '';
    nomineeStatusMessage.value = '';

    try {
      final response = await RemoteService.accountHolderNomineeVerifyOTP(
        clientCode: clientCode,
        otp: otp,
      );
      if (response?.success == true) {
        nomineeRequestSubmitted.value = true;
        nomineeStatusMessage.value = response?.message ??
            'Nominee change request successfully submitted.';
        return true;
      }
      nomineeErrorMessage.value =
          response?.message ?? 'OTP verification failed.';
      return false;
    } on HttpException catch (error) {
      nomineeErrorMessage.value = error.message;
      return false;
    } catch (_) {
      nomineeErrorMessage.value = 'Unable to verify OTP. Please try again.';
      return false;
    } finally {
      nomineeIsLoading.value = false;
    }
  }
}

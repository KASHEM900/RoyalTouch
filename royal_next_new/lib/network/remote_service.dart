// ...imports...
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
// ...existing code...
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/model/applied_ipo_model.dart';
import 'package:royal_next_app/model/app_version_response.dart';
import 'package:royal_next_app/model/bo_acHolder_bank_model.dart';
import 'package:royal_next_app/model/cbbl_payment.dart';
import 'package:royal_next_app/model/cdbl_bulk_response.dart';
import 'package:royal_next_app/model/cdbl_info.dart';
import 'package:royal_next_app/model/client_update_check_response.dart';
import 'package:royal_next_app/model/confirmation_model.dart';
import 'package:royal_next_app/model/detail_model.dart';
import 'package:royal_next_app/model/eft_status_model.dart';
import 'package:royal_next_app/model/error_response.dart';
import 'package:royal_next_app/model/ipo_detail_model.dart';
import 'package:royal_next_app/model/ipo_genie_status_model.dart';
import 'package:royal_next_app/model/ipo_list_model.dart';
import 'package:royal_next_app/model/itemByCodeModel.dart';
import 'package:royal_next_app/model/ledger_bal_model.dart';
import 'package:royal_next_app/model/ledger_model.dart';
import 'package:royal_next_app/model/login_response_model.dart';
import 'package:royal_next_app/model/market_model.dart';
import 'package:royal_next_app/model/market_volume_model.dart';
import 'package:royal_next_app/model/nominee_update_model.dart';
import 'package:royal_next_app/model/otp_response.dart';
import 'package:royal_next_app/model/portfolio_live_model.dart';
import 'package:royal_next_app/model/portfolio_model.dart';
import 'package:royal_next_app/model/receipt_model.dart';
import 'package:royal_next_app/model/server_response.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:royal_next_app/model/virtual_bank_account_model.dart';
import 'package:royal_next_app/model/bo_registration_model.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/model/bo_Acc_branch_AcT_model.dart';
import 'package:royal_next_app/model/bo_acHolder_model.dart';
import 'package:royal_next_app/model/bo_Second_AcHolder_model.dart';
import 'package:royal_next_app/model/bo_acHolder_address_model.dart';

class RemoteService extends GetConnect {
  //static const _baseUrl = "https://royaltouch.royalcapitalbd.com/";
  static const _baseUrl = "http://159.21.2.56:5000/";
  //static const _baseUrl = "http://159.21.2.56:59920/";
  static var client = http.Client();

  static Future<AppVersionResponse> fetchAppVersion() async {
    final uri = Uri.parse("${_baseUrl}api/AppVersion/GetAppVersion");
    final response = await client.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'App version request failed with status ${response.statusCode}.',
        uri: uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid app version response.');
    }

    return AppVersionResponse.fromJson(decoded);
  }

  @override
  bool get allowAutoSignedCert => true;

  static Future<LoginResponse> fetchUser(
      String mobileNo, String password) async {
    var url = Uri.parse("${_baseUrl}api/Login");
    String rKey = 'royal';
    int version = 17;
    var response = await client.post(url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({
          'mobileNo': mobileNo,
          'password': password,
          'rKey': rKey,
          'Version': version,
        }));

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");
    if (response.statusCode == 200) {
      return loginResponseFromJson(response.body);
    } else {
      return loginResponseFromJson(response.body);
    }
  }

  static Future<List<UserCodes>?> fetchCodes() async {
    Map<String, String> queryParams = {
      'mobileNo': AppConstants.sharedPreference.read("mobile"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;

    final uri = Uri.parse("${_baseUrl}api/UserViewAllCodes")
        .replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      return userCodesFromJson(response.body);
    }
    return null;
  }

  static Future<AccountDetailsResponse> fetchAccountDetails(
    String clientCode,
  ) async {
    final url = Uri.parse("${_baseUrl}api/VirtualBank/account-details");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({'ClientCode': clientCode}),
    );

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid account details response.');
    }

    final message = decoded['message']?.toString();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        message?.isNotEmpty == true
            ? message!
            : 'Failed to retrieve bank account details.',
        uri: url,
      );
    }

    final result = AccountDetailsResponse.fromJson(decoded);
    if (!result.success) {
      throw HttpException(
        message?.isNotEmpty == true
            ? message!
            : 'Failed to retrieve bank account details.',
        uri: url,
      );
    }
    return result;
  }

  static Future<OtpResponse?> fetchOtpRegistration(
      String mobileNo, String getway) async {
    var url = Uri.parse("${_baseUrl}api/registration");
    var response = await client.post(url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({
          'mobileNo': mobileNo,
          'message': "Otp",
          'getway': getway,
        }));

    if (response.statusCode == 200) {
      //if (kDebugMode) {
      //print("body" + response.body);
      //}
      return otpResponseFromJson(response.body);
    } else {
      //if (kDebugMode) {
      //print("body2" + response.body);
      //}
      Get.snackbar(
        "Message",
        otpResponseFromJson(response.body).message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: Text(
          "Error",
          style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.error,
              fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          otpResponseFromJson(response.body).message,
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
      return null;
    }
  }

  static Future<OtpResponse?> fetchOtpPasswordReset(String mobileNo) async {
    var url = Uri.parse("${_baseUrl}api/forgotpassword");
    var response = await client.post(url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({'mobileNo': mobileNo}));

    if (response.statusCode == 200) {
      //if (kDebugMode) {
      print("BODY:" + response.body);
      //}
      return otpResponseFromJson(response.body);
    } else {
      Get.snackbar(
        "Message",
        otpResponseFromJson(response.body).message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: Text(
          "Error",
          style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.error,
              fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          otpResponseFromJson(response.body).message,
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
      return null;
    }
  }

  static Future<OtpResponse?> fetchOtpPasswordChange(String mobileNo) async {
    var url = Uri.parse("${_baseUrl}api/changepassword");
    var response = await client.post(url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({'mobileNo': mobileNo}));

    if (response.statusCode == 200) {
      return otpResponseFromJson(response.body);
    } else {
      Get.snackbar(
        "Message",
        otpResponseFromJson(response.body).message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: Text(
          "Error",
          style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.error,
              fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          otpResponseFromJson(response.body).message,
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
      return null;
    }
  }

  ///forgot password //backup
  static Future<ServerResponse?> setNewPassword2(
      String mobileNo, String pass, String key) async {
    var url = Uri.parse("${_baseUrl}api/forgotpassword/reset-pass");
    var response = await client.post(url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({'mobileNo': mobileNo, 'pass': pass, 'ukey': key}));
    //print(response.body);
    //print(response.statusCode);
    if (response.statusCode == 200) {
      return serverResponseFromJson(response.body);
    } else {
      return null;
    }
  }

  ///forgot password
  static Future<ServerResponse?> setNewPassword(
      String mobileNo, String pass, String key) async {
    try {
      final url = Uri.parse("${_baseUrl}api/forgotpassword/reset-pass");

      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({
          'mobileNo': mobileNo,
          'pass': pass,
          'ukey': key,
        }),
      );

      if (response.statusCode == 200) {
        return serverResponseFromJson(response.body);
      } else {
        // backend error response (optional parse)
        return serverResponseFromJson(response.body);
      }
    } catch (e) {
      return null;
    }
  }

  static Future<ServerResponse?> setNewPasswordFromChangePassword(
      String mobileNo, String pass, String key) async {
    var url = Uri.parse("${_baseUrl}api/changepassword/change-current-pass");

    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'mobileNo': mobileNo,
        'pass': pass,
        'ukey': key,
      }),
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);

      jsonData["success"] ??= true;

      return ServerResponse.fromJson(jsonData);
    } else {
      return null;
    }
  }

  ///change password
  static Future<ServerResponse?> setNewPasswordFromChangePasswordOld(
      String mobileNo, String pass, String key) async {
    var url = Uri.parse("${_baseUrl}api/changepassword/change-current-pass");
    var response = await client.post(url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({'mobileNo': mobileNo, 'pass': pass, 'ukey': key}));

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return serverResponseFromJson(response.body);
    } else {
      return null;
    }
  }

  static Future<CdblInfo?> fetchCdblInfo() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri =
        Uri.parse("${_baseUrl}api/cdblinfo/info").replace(query: queryString);

    var response = await client.get(uri);
    if (response.statusCode == 200) {
      var jsonString = response.body;
      return cdblInfoFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<LedgerBalModel?> fetchLedgerBalance() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/CurrentLedgerBalance")
        .replace(query: queryString);

    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return ledgerBalModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<ConfirmationModel?> fetchConfirmationInfo(RxString date) async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'date': date.value,
      'key': AppConstants.sharedPreference.read("key")
    };
    String queryString = Uri(queryParameters: queryParams).query;

    final uri =
        Uri.parse("${_baseUrl}api/confirmation").replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return confirmationModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<List<CdblPayment>?> fetchCdblPaymentInfo() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;

    final uri = Uri.parse("${_baseUrl}api/cdblchargereport/code")
        .replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return cdblPaymentFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<PortfolioModel?> fetchPortfolioData() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };
    String queryString = Uri(queryParameters: queryParams).query;

    final uri =
        Uri.parse("${_baseUrl}api/portfolio").replace(query: queryString);
    var response = await client.get(uri);

    //print("Response: " + response.statusCode.toString());

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return portfolioModelFromJson(jsonString);
    } else if (response.statusCode == 404) {
      //print("Errror - 404");

      // ignore: prefer_typing_uninitialized_variables
      var jsonString;

      return portfolioModelFromJson(jsonString);
    } else {
      //handle error
      if (kDebugMode) {
        print("api error");
      }
      return null;
    }
  }

  static Future<PortfolioLiveModel?> fetchPortfolioLiveData() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };
    String queryString = Uri(queryParameters: queryParams).query;

    final uri =
        Uri.parse("${_baseUrl}api/portfoliolive").replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return portfolioLiveModelFromJson(jsonString);
    } else {
      //handle error
      if (kDebugMode) {
        print("api error");
      }
      return null;
    }
  }

  static Future<DetailModel?> fetchDetail(
      RxString formDate, RxString toDate) async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'fromDate': formDate.value,
      'toDate': toDate.value,
      'key': AppConstants.sharedPreference.read("key"),
    };
    String queryString = Uri(queryParameters: queryParams).query;

    final uri = Uri.parse("${_baseUrl}api/portfoliodetails")
        .replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return detailModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<LedgerModel?> fetchClientLedger(
      RxString formDate, RxString toDate) async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'fromDate': formDate.value,
      'toDate': toDate.value,
      'key': AppConstants.sharedPreference.read("key"),
    };
    String queryString = Uri(queryParameters: queryParams).query;

    final uri = Uri.parse("${_baseUrl}api/ledger").replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return ledgerModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<List<ReceiptModel>?> fetchReceipt(
      RxString formDate, RxString toDate) async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'fromDate': formDate.value,
      'toDate': toDate.value,
      'key': AppConstants.sharedPreference.read("key"),
    };
    String queryString = Uri(queryParameters: queryParams).query;

    final uri =
        Uri.parse("${_baseUrl}api/receiptpayment").replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return receiptModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<EftStatusModel?> fetchEftStatus() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri =
        Uri.parse("${_baseUrl}api/EFTStatus").replace(query: queryString);

    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;
      return eftStatusModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future submitEft(String amount, String aCode) async {
    Map<String, String> queryParams = {
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri =
        Uri.parse("${_baseUrl}api/eftsubmit").replace(query: queryString);

    Get.dialog(
        Center(
            child: CustomCircularProgressIndicator(
          logo: Image.asset('assets/logo/icon.png'),
          strokeWidth: 4.0,
          color1: Colors.blue,
          color2: Colors.red,
        )),
        barrierDismissible: false);

    var response = await client.post(uri,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({'aCode': aCode, 'amount': amount}));

    if (response.statusCode == 200) {
      Get.back();

      return errorResponseFromJson(response.body);
    } else {
      Get.back();

      return errorResponseFromJson(response.body);
    }
  }

  static Future<GenieStatusModel?> fetchIpoGenieStatus() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/IPOGenieRegistration/check-status")
        .replace(query: queryString);

    var response = await client.get(uri);

    if (response.statusCode == 200) {
      //print(response.body);
      var jsonString = response.body;
      return genieStatusModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<List<AppliedIpoModel>?> fetchAppliedIpo() async {
    //print(AppConstants.sharedPreference.read("aCode"));

    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/AppliedIPOInformation")
        .replace(query: queryString);

    var response = await client.get(uri);

    if (response.statusCode == 200) {
      //print("BODY");
      //print(response.body);

      var jsonString = response.body;
      //print(response.body);
      return appliedIpoModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<ServerResponse?> applyIpoGenie() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key"),
      'mobileNo': AppConstants.sharedPreference.read("mobile"),
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/IPOGenieRegistration")
        .replace(query: queryString);

    var response = await client.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
    );

    if (response.statusCode == 200) {
      return serverResponseFromJson(response.body);
    } else {
      Get.snackbar(
        "Message",
        otpResponseFromJson(response.body).message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: Text(
          "Error",
          style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.error,
              fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          otpResponseFromJson(response.body).message,
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
      return null;
    }
  }

  static Future<List<IpoListModel>?> fetchIpoList() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/ApplyOnlineIpo/get-ipo-names")
        .replace(query: queryString);

    var response = await client.get(uri);
    if (response.statusCode == 200) {
      var jsonString = response.body;
      return ipoListModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<List<IpoDetailModel>?> fetchIpoDetail(String name) async {
    Map<String, String> queryParams = {
      'iPOName': name,
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/ApplyOnlineIpo/get-ipo-details-info")
        .replace(query: queryString);

    var response = await client.get(uri);
    if (response.statusCode == 200) {
      //print(response.body);
      var jsonString = response.body;
      return ipoDetailModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<ServerResponse?> applyIpo(
      String ipoName, String ledgerBal, String amount) async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'mobileNo': AppConstants.sharedPreference.read("mobile"),
      'key': AppConstants.sharedPreference.read("key"),
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri =
        Uri.parse("${_baseUrl}api/ApplyOnlineIpo").replace(query: queryString);

    var response = await client.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(
          {'IPOName': ipoName, 'LedgerBalance': ledgerBal, 'Amount': amount}),
    );

    if (response.statusCode == 200) {
      return serverResponseFromJson(response.body);
    } else {
      Get.snackbar(
        "Message",
        otpResponseFromJson(response.body).message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: Text(
          "Error",
          style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.error,
              fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          otpResponseFromJson(response.body).message,
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
      return null;
    }
  }

  static Future<List<UserCodes>?> fetchCdblBulkReceive() async {
    Map<String, String> queryParams = {
      'mobileNo': AppConstants.sharedPreference.read("mobile"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;

    final uri =
        Uri.parse("${_baseUrl}api/CDBLBulkReceive").replace(query: queryString);
    var response = await client.get(uri);

    if (response.statusCode == 200) {
      var jsonString = response.body;

      try {
        return userCodesFromJson(jsonString);
      } catch (e) {
        return null;
      }
    } else {
      return null;
    }
  }

  static Future<CdblBulkResponse?> applyCdblBulkReceive() async {
    Map<String, String> queryParams = {
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;

    final uri =
        Uri.parse("${_baseUrl}api/CDBLBulkReceive").replace(query: queryString);
    final requestBody = AppConstants.sharedPreference.read("bulkBody");
    if (kDebugMode) {
      print('[RemoteService] applyCdblBulkReceive: uri -> $uri');
      print(
          '[RemoteService] applyCdblBulkReceive: requestBody -> $requestBody');
    }

    try {
      var response = await client.post(
        uri,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: requestBody,
      );

      if (kDebugMode) {
        print(
            '[RemoteService] applyCdblBulkReceive: status -> ${response.statusCode}');
        print(
            '[RemoteService] applyCdblBulkReceive: response -> ${response.body}');
      }

      if (response.statusCode == 200) {
        return cdblBulkResponseFromJson(response.body);
      } else {
        return null;
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('[RemoteService] applyCdblBulkReceive: exception -> $e');
        print(st);
      }
      return null;
    }
  }

  static Future<ServerResponse?> insertToDb() async {
    Map<String, String> queryParams = {
      'rCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;

    final uri =
        Uri.parse("${_baseUrl}api/CDBLBulkReceive").replace(query: queryString);
    final requestBody = jsonEncode({
      "mr_no": AppConstants.sharedPreference.read("MrNo"),
    });

    if (kDebugMode) {
      print('[Remote] insertToDb: uri -> $uri');
      print('[Remote] insertToDb: requestBody -> $requestBody');
    }

    try {
      var response = await client.put(
        uri,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: requestBody,
      );

      if (kDebugMode) {
        print('[Remote] insertToDb: status -> ${response.statusCode}');
        print('[Remote] insertToDb: body -> ${response.body}');
      }

      if (response.statusCode == 200) {
        try {
          return serverResponseFromJson(response.body);
        } catch (e) {
          if (kDebugMode) print('[Remote] insertToDb: parse error -> $e');
          return ServerResponse(message: 'OK', success: true);
        }
      } else if (response.statusCode == 204) {
        return ServerResponse(message: 'No Content', success: true);
      } else {
        try {
          return serverResponseFromJson(response.body);
        } catch (e) {
          if (kDebugMode)
            print('[Remote] insertToDb: error response parse -> $e');
          return null;
        }
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('[Remote] insertToDb: exception -> $e');
        print(st);
      }
      return null;
    }
  }

  static Future<List<IndexModel>?> fetchIndexDetail() async {
    Map<String, String> queryParams = {
      // 'iPOName': name,
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/MarketStat/getMarketIndex")
        .replace(query: queryString);

    var response = await client.get(uri);

    if (response.statusCode == 200) {
      // print(response.body);
      var jsonString = response.body;
      return indexModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<MarketVolumeModel?> fetchMarketVolume() async {
    Map<String, String> queryParams = {
      // 'iPOName': name,
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/MarketStat/getMarketVolume")
        .replace(query: queryString);

    var response = await client.get(uri);
    if (response.statusCode == 200) {
      // print("market volume" + response.body);
      var jsonString = response.body;
      return volumeInfoFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<List<ItemByCodeModel>?> fetchItemByCodes() async {
    Map<String, String> queryParams = {
      'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/MarketStat/getItemPriceByCode")
        .replace(query: queryString);

    var response = await client.get(uri);
    if (response.statusCode == 200) {
      var jsonString = response.body;
      return itemsModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<List<ItemByCodeModel>?> fetchAllHotItems() async {
    Map<String, String> queryParams = {
      // 'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/MarketStat/getItemPrice")
        .replace(query: queryString);

    var response = await client.get(uri);
    if (response.statusCode == 200) {
      var jsonString = response.body;
      return itemsModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  static Future<List<ItemByCodeModel>?> fetchAllLoseItems() async {
    Map<String, String> queryParams = {
      // 'aCode': AppConstants.sharedPreference.read("aCode"),
      'key': AppConstants.sharedPreference.read("key")
    };

    String queryString = Uri(queryParameters: queryParams).query;
    final uri = Uri.parse("${_baseUrl}api/MarketStat/getLoseItemPrice")
        .replace(query: queryString);

    var response = await client.get(uri);
    if (response.statusCode == 200) {
      var jsonString = response.body;
      return itemsModelFromJson(jsonString);
    } else {
      //handle error
      return null;
    }
  }

  /// INFORMATION UPDATE SERVICE START//

  static Future<ClientUpdateCheckResponse> checkClientUpdateRequest({
    required String clientCode,
    required String section,
  }) async {
    final url = Uri.parse("${_baseUrl}api/InformationUpdate/check");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'Section': section,
      }),
    );

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid update request check response.');
    }

    final result = ClientUpdateCheckResponse.fromJson(decoded);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderAddressGetOTP({
    required String clientCode,
    required String country,
    required String state,
    required String city,
    required String zipCode,
    required String address,
    required String imagePath,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderAddressGetOTP");
    final request = http.MultipartRequest('POST', url)
      ..fields['ClientCode'] = clientCode
      ..fields['Country'] = country
      ..fields['State'] = state
      ..fields['City'] = city
      ..fields['ZipCode'] = zipCode
      ..fields['Address'] = address
      ..files.add(await http.MultipartFile.fromPath('Image', imagePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid address OTP response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderAddressVerifyOTP({
    required String clientCode,
    required String otp,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderAddressVerifyOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'OTP': otp,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid address verification response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderBankGetOTP({
    required String clientCode,
    required String bankName,
    required String district,
    required String branchName,
    required String accountNumber,
    required String routingNumber,
    required String imagePath,
  }) async {
    final url =
        Uri.parse("${_baseUrl}api/InformationUpdate/accountHolderBankGetOTP");
    final request = http.MultipartRequest('POST', url)
      ..fields['ClientCode'] = clientCode
      ..fields['BankName'] = bankName
      ..fields['District'] = district
      ..fields['BranchName'] = branchName
      ..fields['AccountNumber'] = accountNumber
      ..fields['RoutingNumber'] = routingNumber
      ..files.add(await http.MultipartFile.fromPath('Image', imagePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid bank OTP response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderBankVerifyOTP({
    required String clientCode,
    required String otp,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderBankVerifyOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'OTP': otp,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid bank verification response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderMobileGetOTP({
    required String clientCode,
    required String newMobile,
    required String confirmMobile,
  }) async {
    final url =
        Uri.parse("${_baseUrl}api/InformationUpdate/accountHolderMobileGetOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'NewMobile': newMobile,
        'ConfirmMobile': confirmMobile,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid mobile OTP response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderMobileVerifyOTP({
    required String clientCode,
    required String otp,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderMobileVerifyOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'OTP': otp,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid mobile verification response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderEmailGetOTP({
    required String clientCode,
    required String oldEmail,
    required String newEmail,
    required String confirmEmail,
  }) async {
    final url =
        Uri.parse("${_baseUrl}api/InformationUpdate/accountHolderEmailGetOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'OldEmail': oldEmail,
        'NewEmail': newEmail,
        'ConfirmEmail': confirmEmail,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid email OTP response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderEmailVerifyOTP({
    required String clientCode,
    required String otp,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderEmailVerifyOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'OTP': otp,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid email verification response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderETINGetOTP({
    required String clientCode,
    required String newTIN,
    required String confirmTIN,
    required String imagePath,
  }) async {
    final url =
        Uri.parse("${_baseUrl}api/InformationUpdate/accountHolderETINGetOTP");
    final request = http.MultipartRequest('POST', url)
      ..fields['ClientCode'] = clientCode
      ..fields['NewTIN'] = newTIN
      ..fields['ConfirmTIN'] = confirmTIN
      ..files.add(await http.MultipartFile.fromPath('Image', imagePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid E-TIN OTP response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderETINVerifyOTP({
    required String clientCode,
    required String otp,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderETINVerifyOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'OTP': otp,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid E-TIN verification response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderNomineeGetOTP({
    required String clientCode,
    required List<NomineeUpdateData> nominees,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderNomineeGetOTP");
    final request = http.MultipartRequest('POST', url)
      ..fields['ClientCode'] = clientCode;

    for (var index = 0; index < nominees.length; index++) {
      final nominee = nominees[index];
      final prefix = 'Nominees[$index]';
      request.fields['$prefix.Name'] = nominee.name;
      request.fields['$prefix.Mobile'] = nominee.mobile;
      request.fields['$prefix.Relationship'] = nominee.relationship;
      request.fields['$prefix.Percentage'] = nominee.percentage.toString();
      request.files
        ..add(await http.MultipartFile.fromPath(
            '$prefix.Image', nominee.imagePath))
        ..add(await http.MultipartFile.fromPath(
            '$prefix.NidFront', nominee.nidFrontPath))
        ..add(await http.MultipartFile.fromPath(
            '$prefix.NidBack', nominee.nidBackPath))
        ..add(await http.MultipartFile.fromPath(
            '$prefix.Signature', nominee.signaturePath));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid nominee OTP response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  static Future<ServerResponse?> accountHolderNomineeVerifyOTP({
    required String clientCode,
    required String otp,
  }) async {
    final url = Uri.parse(
        "${_baseUrl}api/InformationUpdate/accountHolderNomineeVerifyOTP");
    final response = await client.post(
      url,
      headers: const <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'ClientCode': clientCode,
        'OTP': otp,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Invalid nominee verification response.');
    }

    final result = ServerResponse.fromJson(responseData);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(result.message, uri: url);
    }
    return result;
  }

  /// INFORMATION UPDATE SERVICE END//

  /// BO Registration API
  static Future<ServerResponse?> registerBO(BORegistration registration) async {
    var url = Uri.parse("${_baseUrl}api/BORegistration");
    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode(registration.toJson()),
    );
    if (response.statusCode == 200) {
      if (kDebugMode) {
        final jsonBody = jsonDecode(response.body); // convert string to Map
        print(
            "Response Body: ${jsonEncode(jsonBody)}"); // optional pretty print
      }
      return serverResponseFromJson(response.body);
    } else {
      Get.snackbar(
        "Message",
        "Registration failed",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Theme.of(Get.context!).colorScheme.background,
        colorText: Theme.of(Get.context!).colorScheme.error,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(4),
        titleText: Text(
          "Error",
          style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.error,
              fontWeight: FontWeight.bold),
        ),
        messageText: Text(
          "Registration failed",
          style: TextStyle(
              color: Theme.of(Get.context!).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600),
        ),
      );
      return null;
    }
  }

  /// BO Login API
  static Future<Map<String, dynamic>?> boLogin(
      String TrackingNo, String Password) async {
    var url = Uri.parse("${_baseUrl}api/BOLogin");
    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'TrackingNo': TrackingNo,
        'Password': Password,
        //'VersionCode': '99',
      }),
    );
    if (response.statusCode == 200 ||
        (response.body
            .contains('Your Online BO Application is already approved'))) {
      final jsonBody = jsonDecode(response.body);
      if (kDebugMode) {
        //print("Response Body2: ${jsonEncode(jsonBody)}");
      }
      return jsonBody;
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> boAccountHolderBranchTypeAC(
      BOAccBranchACT data) async {
    if (kDebugMode) {
      print("Input DATA: ${data.toJson()}");
    }
    var url =
        Uri.parse("${_baseUrl}api/BOAccountHolder/boAccountHolderBranchTypeAC");
    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
      },
      //body: jsonEncode(data.toJson()),
      body: jsonEncode({
        'TRACKINGNO': data.TRACKINGNO,
        'ToC': data.ToC,
        'DesireBranch': data.DesireBranch,
        'RefarralCode': data.RefarralCode,
      }),
    );
    if (kDebugMode) {
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
    }
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> submitAccountHolderInfo(
      BOAccHolder data) async {
    if (kDebugMode) {
      print("Input Data: ${data.toJson()}");
    }
    var url = Uri.parse("${_baseUrl}api/BOAccountHolder/boAccountHolder");
    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8'
      },
      body: jsonEncode(data.toJson()),
    );
    if (kDebugMode) {
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
    }
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> submitSecondAccountHolderInfo(
      BOSecondAccHolder data) async {
    var url = Uri.parse("${_baseUrl}api/BOAccountHolder/boAccountJointHolder");
    print('boAccountJointHolder');
    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8'
      },
      body: jsonEncode(data.toJson()),
    );

    print("BODY: ${data.toJson()}");
    print("STATUS CODE: ${response.statusCode}");
    print("RESPONSE BODY: ${response.body}");
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> submitAccountHolderAddress(
      BOAccHolderAddress data) async {
    var url =
        Uri.parse("${_baseUrl}api/BOAccountHolder/boAccountHolderAddress");
    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8'
      },
      body: jsonEncode(data.toJson()),
    );
    print(data.toJson());
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return null;
    }
  }

  static Future<List<String>> fetchBankList() async {
    var url = Uri.parse("${_baseUrl}api/BOAccountHolderBank/GetBankNameList");
    var response = await client.post(url);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map &&
          decoded['success'] == true &&
          decoded['banklist'] != null) {
        final list = decoded['banklist'] as List;
        // If the API returns a list of maps, extract the correct field
        return list
            .map((item) =>
                item['bankname']?.toString() ??
                item['banklist']?.toString() ??
                '')
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
      } else {
        return [];
      }
    } else {
      return [];
    }
  }

  static Future<List<String>> fetchBankDistrictList(String bankName) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderBank/GetBankDistrictList?bankName=$bankName");
    var response = await client.post(url);
    //print("decode :" + response.body);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map &&
          decoded['success'] == true &&
          decoded['bankDistrictList'] != null) {
        final list = decoded['bankDistrictList'] as List;
        return list
            .map((item) => item['bankdistrict']?.toString() ?? '')
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
      } else {
        return [];
      }
    } else {
      return [];
    }
  }

  static Future<List<String>> fetchBankBranchList(
      String bankName, String districtName) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderBank/GetBankBranchList?bankName=$bankName&districtName=$districtName");
    var response = await client.post(url);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map &&
          decoded['success'] == true &&
          decoded['bankBranchList'] != null) {
        final list = decoded['bankBranchList'] as List;
        return list
            .map((item) => item['bankbranch']?.toString() ?? '')
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
      } else {
        return [];
      }
    } else {
      return [];
    }
  }

  static Future<List<String>> fetchBankRoutingList(
      String bankName, String districtName, String bankBranch) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderBank/GetBankRoutingList?bankName=$bankName&districtName=$districtName&bankBranch=$bankBranch");
    var response = await client.post(url);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map &&
          decoded['success'] == true &&
          decoded['bankRoutingList'] != null) {
        final list = decoded['bankRoutingList'] as List;
        return list
            .map((item) => item['bankrouting']?.toString() ?? '')
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
      } else {
        return [];
      }
    } else {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> submitAccountHolderBank(
      BOAcHolderBankModel data) async {
    var url =
        Uri.parse("${_baseUrl}api/BOAccountHolderBank/boAccountHolderBank");
    var response = await client.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8'
      },
      body: jsonEncode(data.toJson()),
    );
    print(response.body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return null;
    }
  }

  /// A/C Holder Image

  static Future<bool> uploadAccountHolderPhoto(
      String trackingNo, String imagePath) async {
    print("image result2: $trackingNo,$imagePath");
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderIndvPhoto");

    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('fIFile', imagePath));
    var streamedResponse = await request.send();
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> uploadAcHolderNIDFRONTPhoto(
      String trackingNo, String imagePath) async {
    //print("image result2: $trackingNo,$imagePath");
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderIndvNIDFNT");

    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('fNFile', imagePath));
    var streamedResponse = await request.send();
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> uploadAcHolderNIDBCKPhoto(
      String trackingNo, String imagePath) async {
    //print("image result2: $trackingNo,$imagePath");
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderIndvNIDBCK");

    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('fNBFile', imagePath));
    var streamedResponse = await request.send();
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> uploadAcHolderSingaturePhoto(
      String trackingNo, String imagePath) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderIndvSign");

    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('fSFile', imagePath));
    var streamedResponse = await request.send();
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  /// Second A/C Holder Image

  static Future<bool> uploadSecondPhoto(
      String trackingNo, String imagePath) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderJointPhoto");
    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('jIFile', imagePath));
    var streamedResponse = await request.send();
    print(streamedResponse.statusCode);
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> uploadSecondAcHolderNIDFRONTPhoto(
      String trackingNo, String imagePath) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderJointNIDFNT");

    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('jNFile', imagePath));
    var streamedResponse = await request.send();
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> uploadSecondAcHolderNIDBCKPhoto(
      String trackingNo, String imagePath) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderJointNIDBCK");

    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('jNBFile', imagePath));
    var streamedResponse = await request.send();
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> uploadSecondAcHolderSingaturePhoto(
      String trackingNo, String imagePath) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderImages/boAccountHolderJointSign");

    var request = http.MultipartRequest('POST', url);
    request.fields['trackingNo'] = trackingNo;
    request.files.add(await http.MultipartFile.fromPath('jSFile', imagePath));
    var streamedResponse = await request.send();
    if (streamedResponse.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> boPreviewAccountHolder(
      String trackingNo) async {
    var url = Uri.parse(
        "${_baseUrl}api/BOPreviewAccountHolder/boPreviewAccountHolder?trackingNo=$trackingNo");
    var response = await client.get(url);
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        return null;
      }
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> boAccountHolderPaymentMyCall({
    required String username,
    required String mobile,
    required String trackingNo,
  }) async {
    print(trackingNo);
    var url = Uri.parse(
        "${_baseUrl}api/BOAccountHolderPayment/mycall?username=$username&MOBILE=$mobile&trackingNo=$trackingNo");
    var response = await client.post(url);
    if (response.statusCode == 200) {
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        return null;
      }
    } else {
      return null;
    }
  }
}

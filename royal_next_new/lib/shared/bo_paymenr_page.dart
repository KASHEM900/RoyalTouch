import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sslcommerz/model/SSLCAdditionalInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';
import 'package:flutter_sslcommerz/model/SSLCTransactionInfoModel.dart';
import 'package:flutter_sslcommerz/model/SSLCommerzInitialization.dart';
import 'package:flutter_sslcommerz/model/SSLCurrencyType.dart';
import 'package:flutter_sslcommerz/sslcommerz.dart';

import '../widgets/items/bo_congratulations.dart';
import 'package:fluttertoast/fluttertoast.dart';

class BOPaymentPageWidget extends StatefulWidget {
  final String amount;
  final String ip;
  final String transactionId;
  final String trackingNo;
  final String mobileNo;
  const BOPaymentPageWidget({
    Key? key,
    required this.amount,
    required this.ip,
    required this.transactionId,
    required this.trackingNo,
    required this.mobileNo,
  }) : super(key: key);

  @override
  State<BOPaymentPageWidget> createState() => _BOPaymentPageWidgetState();
}

class _BOPaymentPageWidgetState extends State<BOPaymentPageWidget> {
  bool _started = false;
  @override
  void initState() {
    super.initState();
    _startPayment();
  }

  Future<void> _startPayment() async {
    if (_started) return;
    _started = true;
    await BOPaymentPage(
      amount: widget.amount,
      ip: widget.ip,
      transactionId: widget.transactionId,
      trackingNo: widget.trackingNo,
      mobileNo: widget.mobileNo,
    ).initPayment(context);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black54,
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class BOPaymentPage {
  //final PaymentEnum paymentEnum;
  final String amount;
  final String ip;
  final String transactionId;
  final String trackingNo;
  final String mobileNo;

  BOPaymentPage({
    required this.amount,
    required this.ip,
    required this.transactionId,
    required this.trackingNo,
    required this.mobileNo,
  });

  Future<void> initPayment(BuildContext context) async {
    //print("====Transaction ID====");
    //print(transactionId);

    String type = "BO";

    Sslcommerz sslcommerz = Sslcommerz(
        initializer: SSLCommerzInitialization(
            currency: SSLCurrencyType.BDT,
            product_category: "Finance",
            sdkType: SSLCSdkType.LIVE,
            store_id: "royalcapitalbdlive",
            store_passwd: "5EC10D5D9D82013542",
            total_amount: double.parse(amount),
            tran_id: transactionId));

    sslcommerz.addAdditionalInitializer(
        sslcAdditionalInitializer: SSLCAdditionalInitializer(
            valueA: trackingNo, valueB: type, valueC: ip, valueD: mobileNo));

    var result = await sslcommerz.payNow();

    if (result is PlatformException) {
      //print("the response is: " +
      //    result.message.toString() +
      //    " code: " +
      //    result.code);
    } else {
      SSLCTransactionInfoModel model = result;

      Fluttertoast.showToast(
        msg: "Transaction successful: Amount ${model.amount} TK",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 5,
        backgroundColor: const Color.fromARGB(255, 61, 173, 108),
        textColor: Colors.white,
        fontSize: 16.0,
      );
      // Show congratulations page

      if (model.amount != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const BOCongratulationsPage(),
            ),
            (route) => false,
          );
        });
      }
    }
  }
}

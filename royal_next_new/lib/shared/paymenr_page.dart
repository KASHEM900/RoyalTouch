import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sslcommerz/model/SSLCAdditionalInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';
import 'package:flutter_sslcommerz/model/SSLCTransactionInfoModel.dart';
import 'package:flutter_sslcommerz/model/SSLCommerzInitialization.dart';
import 'package:flutter_sslcommerz/model/SSLCurrencyType.dart';
import 'package:flutter_sslcommerz/sslcommerz.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/constants/payment_enum.dart';
import 'package:royal_next_app/controller/cdbl_payment_controller.dart';

class PaymentPage extends StatefulWidget {
  final PaymentEnum paymentEnum;
  final String amount;
  final String ip;
  final String transactionId;

  const PaymentPage({
    Key? key,
    required this.amount,
    required this.paymentEnum,
    required this.ip,
    required this.transactionId,
  }) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final backgroundColor =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF3F6FA);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
    final mutedTextColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final paymentTitle = widget.paymentEnum == PaymentEnum.cdblPayment
        ? 'CDBL payment'
        : 'Online deposit';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Secure payment'),
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          primaryColor,
                          primaryColor.withValues(alpha: 0.78),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Protected checkout',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your payment is processed securely.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.12),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.12 : 0.05,
                          ),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PAYMENT SUMMARY',
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                paymentTitle,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Divider(color: mutedTextColor.withValues(alpha: 0.2)),
                        const SizedBox(height: 14),
                        Text(
                          'Total amount',
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '৳ ${widget.amount}',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_isProcessing)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Connecting to the payment gateway. Please wait and do not close this screen.',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: _processPayment,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text(
                          'Proceed to payment',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user_outlined,
                          size: 16, color: mutedTextColor),
                      const SizedBox(width: 6),
                      Text(
                        'Secure transaction • BDT',
                        style: TextStyle(color: mutedTextColor, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _processPayment() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      await _initPayment();
    } catch (e) {
      _showErrorToast('Unable to start payment. Please try again.');
      print('Payment error: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _initPayment() async {
    try {
      var mrNo = AppConstants.sharedPreference.read("MrNo").toString();
      var rCode = AppConstants.sharedPreference.read("aCode").toString();
      var mobileNo = AppConstants.sharedPreference.read("phone").toString();
      String type =
          widget.paymentEnum == PaymentEnum.cdblPayment ? "CDBL" : "secondary";

      Sslcommerz sslcommerz = Sslcommerz(
          initializer: SSLCommerzInitialization(
              currency: SSLCurrencyType.BDT,
              product_category: "Finance",
              sdkType: SSLCSdkType.LIVE,
              store_id: "royalcapitalbdlive",
              store_passwd: "5EC10D5D9D82013542",
              total_amount: double.parse(widget.amount),
              tran_id: widget.transactionId));

      // Add initializer based on payment type
      if (widget.paymentEnum == PaymentEnum.cdblPayment) {
        sslcommerz.addAdditionalInitializer(
            sslcAdditionalInitializer: SSLCAdditionalInitializer(
                valueA: mrNo,
                valueB: type,
                valueC: widget.ip,
                valueD: mobileNo));
      } else {
        sslcommerz.addAdditionalInitializer(
            sslcAdditionalInitializer: SSLCAdditionalInitializer(
                valueA: rCode,
                valueB: type,
                valueC: widget.ip,
                valueD: mobileNo));
      }

      // Call payment
      var result = await sslcommerz.payNow();

      if (!mounted) return;

      // Handle result
      if (result == null) {
        _showErrorToast("Payment cancelled by user");
        Navigator.pop(context);
        return;
      }

      // Check if result has amount property (successful transaction)
      if (result.runtimeType.toString().contains("SSLCTransactionInfoModel")) {
        try {
          final amount = result.amount;
          _showSuccessToast("Transaction successful: Amount $amount TK");

          // Insert to DB for CDBL payment
          if (widget.paymentEnum == PaymentEnum.cdblPayment) {
            try {
              CdblPaymentController controller = Get.find();

              final success = await controller.insertToDb();

              // Close the progress dialog
              if (Get.isDialogOpen ?? false) Get.back();

              if (success) {
                _showSuccessToast('Transaction recorded.');
              } else {
                _showErrorToast('Transaction update failed. It will retry.');
              }
            } catch (e) {
              if (Get.isDialogOpen ?? false) Get.back();
              print("Controller error: $e");
              _showErrorToast('Transaction update failed.');
            }
          }

          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.pop(context);
            }
          });
        } catch (e) {
          _showSuccessToast("Payment successful!");
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.pop(context);
            }
          });
        }
        return;
      }

      // If we get here, it's an error
      _showErrorToast("Payment failed. Please try again.");
    } catch (e) {
      _showErrorToast('Payment could not be completed. Please try again.');
      print("Payment error: $e");
    }
  }

  void _showErrorToast(String message) {
    try {
      Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.CENTER,
          timeInSecForIosWeb: 5,
          backgroundColor: const Color.fromARGB(255, 220, 53, 69),
          textColor: Colors.white,
          fontSize: 16.0);
    } catch (e) {
      print("Toast error: $e");
    }
  }

  void _showSuccessToast(String message) {
    try {
      Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.CENTER,
          timeInSecForIosWeb: 5,
          backgroundColor: const Color.fromARGB(255, 61, 173, 108),
          textColor: Colors.white,
          fontSize: 16.0);
    } catch (e) {
      print("Toast error: $e");
    }
  }
}

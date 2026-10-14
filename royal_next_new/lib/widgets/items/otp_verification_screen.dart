import 'package:flutter/material.dart';
//import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/controller/otp_controller.dart';
import 'package:royal_next_app/helper/CustomColors.dart';
//import 'package:royal_next_app/shared/app_bar_custom.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String otpKey;
  final String otp;
  final String title;

  const OtpVerificationScreen(
      this.phoneNumber, this.otp, this.otpKey, this.title,
      {super.key});

  @override
  _OtpVerificationScreenState createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  bool isOtpSent = false;
  final OtpController _otpController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Stack(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 24.0),
                child: MaterialButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  color: Colors.white,
                  textColor: Theme.of(context).primaryColor,
                  padding: const EdgeInsets.all(8),
                  shape: const CircleBorder(),
                  child: const Icon(
                    Icons.arrow_back,
                    size: 24,
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildLogo(),
                  _buildContainer(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 96),
          child: Image.asset('assets/logo/logo.png', height: 45),
          // Image.asset('assets/images/logo.png'),
        )
      ],
    );
  }

  Widget _buildContainer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        ClipRRect(
          borderRadius: const BorderRadius.all(
            Radius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.background,
              ),
              child: Form(
                key: _otpController.otpFormKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    const SizedBox(
                      height: 16,
                    ),
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(
                      height: 32,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        "An OTP is sent to ${widget.phoneNumber}",
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    _buildOtpRow(),
                    const SizedBox(
                      height: 32,
                    ),
                    _buildNextButton(),
                    const SizedBox(
                      height: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: TextFormField(
        //enabled: !_controller.isLoading.value,
        keyboardType: TextInputType.number,
        controller: _otpController.otpTextController,
        maxLength: 6,
        buildCounter: (BuildContext context,
                {int? currentLength, int? maxLength, bool? isFocused}) =>
            null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (value) {
          return _otpController.validateOtp(value!);
        },
        onSaved: (value) {
          _otpController.otpText = value!;
        },
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(25)),
          ),
          hintText: '6 Digits OTP',
          hintStyle: TextStyle(color: CustomColors.TextColor),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        Container(
          height: 1.2 * (MediaQuery.of(context).size.height / 20),
          width: 7 * (MediaQuery.of(context).size.width / 10),
          margin: const EdgeInsets.only(bottom: 8),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              elevation: 4.0,
              backgroundColor: Colors.blue[300],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30.0),
              ),
            ),
            onPressed: () {
              _otpController.checkOtp(
                  widget.phoneNumber, widget.otp, widget.otpKey, widget.title);
              /*Navigator.push(
                  Get.context,
                  MaterialPageRoute(
                      builder: (context) => PasswordCreateScreen(
                            serverKey: key,
                            password: _otpTextEdit.value.toString(),
                          )));*/
            },
            child: const Text(
              "Verify",
              style: TextStyle(
                color: Colors.black,
                letterSpacing: 1.5,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

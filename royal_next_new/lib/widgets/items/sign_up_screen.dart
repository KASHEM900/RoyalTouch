import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/controller/otp_controller.dart';
import 'package:royal_next_app/helper/CustomColors.dart';

class SignUpScreen extends StatefulWidget {
  final String title;

  const SignUpScreen({super.key, required this.title});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _editPhoneController = TextEditingController();
  String _selectedOtpMethod = 'sms';

  @override
  void dispose() {
    _editPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
          padding: const EdgeInsets.symmetric(vertical: 106),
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
                  color: Color.fromARGB(255, 167, 164, 164),
                  blurRadius: 10,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              decoration: BoxDecoration(
                color: Colors.white, // Set background color to white
              ),
              child: Form(
                key: _formKey,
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
                    _buildNumberRow(),
                    const SizedBox(
                      height: 32,
                    ),
                    _buildOtpMethodSelector(),
                    const SizedBox(
                      height: 24,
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

  Widget _buildOtpMethodSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Send OTP via',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildOtpMethodOption(
                  value: 'sms',
                  label: 'SMS',
                  description: 'Text message',
                  icon: Icons.sms_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildOtpMethodOption(
                  value: 'mail',
                  label: 'Email',
                  description: 'Email address',
                  icon: Icons.mail_outline,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtpMethodOption({
    required String value,
    required String label,
    required String description,
    required IconData icon,
  }) {
    final isSelected = _selectedOtpMethod == value;
    final primaryColor = Theme.of(context).primaryColor;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedOtpMethod = value;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? primaryColor : Colors.grey.shade600,
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? primaryColor : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: primaryColor, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberRow() {
    //String pattern = r'(^(?:\+88|01)?\d{11}$)';
    String pattern = r'^(?:\+?[1-9]\d{0,2}[\s-]?)?(?:\d[\s-]?){7,14}\d$';
    RegExp regExp = RegExp(pattern);

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: TextFormField(
        //enabled: !_controller.isLoading.value,
        controller: _editPhoneController,
        keyboardType: TextInputType.phone,
        maxLength: 15,
        buildCounter: (BuildContext context,
                {int? currentLength, int? maxLength, bool? isFocused}) =>
            null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Phone number can not be empty";
          } else if (!regExp.hasMatch(value)) {
            return 'Please enter valid mobile number';
          }
          return null;
        },
        onChanged: (value) {
          setState(() {
            //phone = value;
          });
        },
        decoration: const InputDecoration(
          contentPadding:
              EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(25)),
          ),
          hintText: 'Phone number',
          hintStyle: TextStyle(color: CustomColors.TextColor),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    final OtpController otpController = Get.put(OtpController());
    bool enableButton = true;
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
              if (enableButton) {
                if (_formKey.currentState!.validate()) {
                  otpController.fetchOtp(
                    _editPhoneController.text,
                    widget.title,
                    _selectedOtpMethod,
                  );
                }
              } else {
                return;
              }
            },
            child: Obx(() {
              if (otpController.isLoading.value) {
                enableButton = false;
                return const CircularProgressIndicator();
              } else {
                return const Text(
                  "Next",
                  style: TextStyle(
                    color: Colors.black,
                    letterSpacing: 1.5,
                    fontSize: 18,
                  ),
                );
              }
            }),
          ),
        ),
      ],
    );
  }
}

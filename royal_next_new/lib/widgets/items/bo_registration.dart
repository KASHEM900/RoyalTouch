import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/finance_app.dart';
import 'package:royal_next_app/model/bo_registration_model.dart';
import 'package:royal_next_app/controller/bo_registration_controller.dart';
import 'package:royal_next_app/widgets/login/home_page.dart';
import 'package:royal_next_app/widgets/items/bo_registration_otp.dart';
import 'package:royal_next_app/widgets/items/bo_login.dart';

class BORegistrationPage extends StatefulWidget {
  const BORegistrationPage({Key? key}) : super(key: key);

  @override
  State<BORegistrationPage> createState() => _BORegistrationPageState();
}

class _BORegistrationPageState extends State<BORegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _promoCodeController = TextEditingController();
  final BORegistrationController _controller =
      Get.put(BORegistrationController());

  void _register() async {
    if (_formKey.currentState!.validate()) {
      BORegistration registration = BORegistration(
        TrackingNo: '',
        FirstName: _firstNameController.text.trim(),
        LastName: _lastNameController.text.trim(),
        Email: _emailController.text.trim(),
        Mobile: _mobileController.text.trim(),
        Password: '',
        PromoCode: _promoCodeController.text.trim(),
      );
      await _controller.registerBO(registration);
      if (_controller.registrationSuccess.value) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Success', style: TextStyle(color: Colors.green)),
            content: const Text(
                'Registration completed! OTP sent to your mobile.',
                style: TextStyle(color: Colors.black)),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BORegistrationOtpPage(),
                    ),
                  );
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else if (_controller.errorMessage.value.isNotEmpty) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Error', style: TextStyle(color: Colors.red)),
            content: Text(_controller.errorMessage.value,
                style: TextStyle(color: Colors.black)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF337AB7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: const Color(0xFF337AB7), // Blue background
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Welcome To',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF337AB7))),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/logo/logo.png', height: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                                text: 'ROYAL ',
                                style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF337AB7))),
                            TextSpan(
                                text: 'CAPITAL',
                                style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD32F2F))),
                          ],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Register to Start your Journey',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF337AB7))),
                const SizedBox(height: 18),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildField(_firstNameController, 'First Name'),
                      const SizedBox(height: 8),
                      _buildField(_lastNameController, 'Last Name'),
                      const SizedBox(height: 8),
                      _buildField(_mobileController, 'Mobile Number',
                          keyboardType: TextInputType.phone),
                      const SizedBox(height: 8),
                      _buildField(_emailController, 'Email',
                          keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 8),
                      const Align(
                        alignment: Alignment.center,
                        child: Text('Enter Promo Code (If Any)',
                            style: TextStyle(
                                color: Color(0xFFD32F2F),
                                fontWeight: FontWeight.bold)),
                      ),
                      _buildField(_promoCodeController, 'Promo Code',
                          fontWeight: FontWeight.bold),
                      const SizedBox(height: 18),
                      Obx(() => SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF337AB7),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: _controller.isLoading.value
                                  ? null
                                  : _register,
                              child: _controller.isLoading.value
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text('Continue To Registration',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                            ),
                          )),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('If Already Registered then click ',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const BOLoginPage(),
                                ),
                              );
                            },
                            child: const Text('Sign In',
                                style: TextStyle(
                                    color: Color(0xFFD32F2F),
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      /*const Divider(),
                      const SizedBox(height: 8),
                      const Text(
                        '★ বাংলাদেশের বাইরে থেকে একাউন্ট খুলতে হলে আপনি অবস্থানরত দেশের\nকান্ট্রি কোড সহ সেই দেশের WhatsApp নাম্বার দিন',
                        style: TextStyle(
                            color: Color(0xFFD32F2F),
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                        textAlign: TextAlign.center,
                      ),*/
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String hint,
      {TextInputType keyboardType = TextInputType.text,
      bool obscureText = false,
      FontWeight fontWeight = FontWeight.normal}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: TextStyle(color: Colors.black, fontWeight: fontWeight),
      decoration: InputDecoration(
        label: Center(
            child: Text(hint, style: const TextStyle(color: Colors.black))),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFB0B0B0), width: 2),
          borderRadius: BorderRadius.circular(30),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFF337AB7), width: 2),
          borderRadius: BorderRadius.circular(30),
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFB0B0B0), width: 2),
          borderRadius: BorderRadius.circular(30),
        ),
        fillColor: const Color(0xFFEFEFEF),
        filled: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      textAlign: TextAlign.center,
      inputFormatters: [
        TextInputFormatter.withFunction(
          (oldValue, newValue) => TextEditingValue(
            text: newValue.text.toUpperCase(),
            selection: newValue.selection,
          ),
        ),
      ],
      validator: (value) {
        if (hint == 'Promo Code') {
          return null; // Promo Code is optional
        }
        if (value == null || value.trim().isEmpty) {
          return '$hint is required';
        }
        if (hint == 'Mobile Number' && value.length < 11) {
          return 'Enter valid mobile number';
        }
        if (hint == 'Email' && !value.contains('@')) {
          return 'Enter valid email';
        }
        return null;
      },
    );
  }
}

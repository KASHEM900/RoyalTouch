import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/controller/bo_login_controller.dart';
import 'package:royal_next_app/widgets/items/bo_registration.dart';
import 'package:royal_next_app/widgets/items/bo_acc_branch_act.dart';

class BOLoginPage extends StatefulWidget {
  const BOLoginPage({Key? key}) : super(key: key);

  @override
  State<BOLoginPage> createState() => _BOLoginPageState();
}

class _BOLoginPageState extends State<BOLoginPage> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final BOLoginController _controller = Get.put(BOLoginController());
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  void _login() async {
    if (_formKey.currentState!.validate()) {
      await _controller.login(
        _idController.text.trim(),
        _passwordController.text.trim(),
      );
      if (_controller.loginSuccess.value) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BOAccBranchACTPage(),
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error', style: TextStyle(color: Colors.red)),
            content: Text(_controller.errorMessage.value),
            backgroundColor: Colors.white,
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

  Widget _buildField(TextEditingController controller, String hint,
      {bool obscureText = false,
      TextInputType keyboardType = TextInputType.text,
      FontWeight fontWeight = FontWeight.normal}) {
    bool isPassword = hint.toLowerCase().contains('password');
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : obscureText,
      keyboardType: keyboardType,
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
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              )
            : null,
      ),
      textAlign: TextAlign.center,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$hint is required';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const BORegistrationPage(),
              ),
            );
          },
        ),
      ),
      backgroundColor: const Color(0xFF1565C0),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 70),
                      _buildField(_idController, 'Temporary ID'),
                      const SizedBox(height: 16),
                      _buildField(_passwordController, 'Password',
                          obscureText: true),
                      const SizedBox(height: 50),
                      Obx(() => SizedBox(
                            width: 260, // Make button smaller
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1565C0),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8), // Less vertical padding
                              ),
                              onPressed:
                                  _controller.isLoading.value ? null : _login,
                              child: _controller.isLoading.value
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text('Login',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                            ),
                          )),
                      const SizedBox(height: 120),
                      const Text(
                        'For Login, use the ID and Password sent to your email.',
                        style: TextStyle(
                            color: Color(0xFFD32F2F),
                            fontWeight: FontWeight.bold,
                            fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Image.asset('assets/logo/logo.png', height: 48),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

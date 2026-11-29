import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/auth_controller.dart';
import 'package:royal_next_app/model/login_response_model.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/services/biometric_service.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/animated_image.dart';
import 'package:royal_next_app/widgets/biometric_icon.dart';

import 'package:royal_next_app/widgets/items/sign_up_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:local_auth/local_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _textFieldController = TextEditingController();
  var rememberMe = false;
  var isBiometricAvailable = false;
  var _isPasswordVisible = false;

  String mobileNo = '';
  String password = '';

  final userData = GetStorage();
  final _controller = Get.put(AuthController());
  final _formKey = GlobalKey<FormState>();
  final BiometricService _biometricService = BiometricService();
  final LocalAuthentication _localAuth = LocalAuthentication();

  late final LoginResponse response;
  late final bool loginSuccessful;

  Future<void> _saveUserId(String mobileNo, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mobileNo', mobileNo);
    await prefs.setString('password', password);
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _textFieldController.text = prefs.getString('mobileNo') ?? '';
      mobileNo = _textFieldController.text;
    });
  }

  Future<void> _checkBiometricAvailability() async {
    bool isAvailable = await _biometricService.isBiometricAvailable();
    setState(() {
      isBiometricAvailable = isAvailable;
    });
  }

  Future<void> _authenticateWithBiometrics() async {
    try {
      // Check if biometric is available
      if (!isBiometricAvailable) {
        Fluttertoast.showToast(
          msg: "Biometric authentication is not available on this device",
          toastLength: Toast.LENGTH_LONG,
        );
        return;
      }

      // Check if biometric is enabled in the app
      bool isBiometricEnabled = await _biometricService.isBiometricEnabled();
      if (!isBiometricEnabled) {
        Fluttertoast.showToast(
          msg:
              "Biometric login is not enabled. Please login with your credentials first",
          toastLength: Toast.LENGTH_LONG,
        );
        return;
      }

      // Check if it's the first time using biometrics
      bool isFirstTime = await _biometricService.isFirstTimeFingerprint();
      if (isFirstTime) {
        // If it's the first time, show the registration dialog
        _showBiometricRegistrationDialog();
        return;
      }

      // Try to authenticate with biometrics
      bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Scan your biometric to authenticate',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (authenticated) {
        // Authentication successful, get saved credentials
        Map<String, String> credentials =
            await _biometricService.getSavedCredentials();
        String savedMobileNo = credentials['mobileNo'] ?? '';
        String savedPassword = credentials['password'] ?? '';

        if (savedMobileNo.isNotEmpty && savedPassword.isNotEmpty) {
          // Try to login with saved credentials
          bool loginSuccess =
              await _controller.fetchLoginInfo(savedMobileNo, savedPassword);
          if (loginSuccess && mounted) {
            _navigateToHome();
          }
        } else {
          Fluttertoast.showToast(
            msg:
                "No saved credentials found. Please login with your credentials first",
            toastLength: Toast.LENGTH_LONG,
          );
        }
      } else {
        // Authentication failed or was canceled
        Fluttertoast.showToast(
          msg: "Biometric authentication failed or was canceled",
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      // Handle specific error messages
      String errorMsg = "Error during biometric authentication";
      if (e.toString().contains("NotAvailable")) {
        errorMsg = "Biometric authentication is not available on this device";
      } else if (e.toString().contains("notEnrolled")) {
        errorMsg = "No biometrics are enrolled on this device";
      } else if (e.toString().contains("passcodeNotSet")) {
        errorMsg = "Please set up screen lock on your device first";
      } else if (e.toString().contains("lockedOut")) {
        errorMsg = "Too many attempts. Try again later";
      }

      Fluttertoast.showToast(
        msg: errorMsg,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushNamed("/home");
    context
        .read<LoginStageIndexProvider>()
        .set_finance_app_login_stage_index(0);
  }

  // Show biometric registration dialog
  Future<void> _showBiometricRegistrationDialog() async {
    if (!mounted) return;

    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Biometric Authentication Setup'),
          content: SingleChildScrollView(
            child: ListBody(
              children: const [
                BiometricIcon(
                  size: 50,
                  color: Colors.blue,
                ),
                SizedBox(height: 20),
                Text(
                    'Would you like to set up biometric authentication for faster login?'),
                SizedBox(height: 10),
                Text(
                  'This will allow you to log in using your biometrics instead of entering your password each time.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Skip'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('Set Up'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (result == true) {
      // User wants to set up biometrics
      await _registerBiometric();
    } else {
      // User skipped biometric registration
      _navigateToHome();
    }
  }

  // Register biometric
  Future<void> _registerBiometric() async {
    try {
      // Show instructions dialog
      if (mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Biometric Setup'),
              content: SingleChildScrollView(
                child: ListBody(
                  children: const [
                    BiometricIcon(
                      size: 50,
                      color: Colors.blue,
                    ),
                    SizedBox(height: 20),
                    Text('Use your biometric to register.'),
                    SizedBox(height: 10),
                    Text(
                      'You will need to scan your biometric to complete the setup.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Continue'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }

      // Try to authenticate with biometrics
      bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Scan your biometric to register',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      // Save credentials if authentication is successful
      if (authenticated) {
        // Get current credentials
        String mobileNo = _textFieldController.text;
        String password = this.password;

        // Save credentials for biometric login
        await _biometricService.saveBiometricCredentials(mobileNo, password);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Biometric registration successful!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          _navigateToHome();
        }
      } else {
        // Show failure message and navigate anyway
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Biometric registration failed. You can try again later.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
          _navigateToHome();
        }
      }
    } catch (e) {
      // Handle specific error messages
      String errorMsg = "Error during biometric registration";
      if (e.toString().contains("NotAvailable")) {
        errorMsg = "Biometric authentication is not available on this device";
      } else if (e.toString().contains("notEnrolled")) {
        errorMsg = "No biometrics are enrolled on this device";
      } else if (e.toString().contains("passcodeNotSet")) {
        errorMsg = "Please set up screen lock on your device first";
      } else if (e.toString().contains("lockedOut")) {
        errorMsg = "Too many attempts. Try again later";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        _navigateToHome();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserId();
    _checkBiometricAvailability();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 20.0),
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(217),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(26),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Back button
                    Align(
                      alignment: Alignment.topLeft,
                      child: IconButton(
                        onPressed: () {
                          // Navigate back to landing page (HomePage)
                          context
                              .read<LoginStageIndexProvider>()
                              .set_finance_app_login_stage_index(0);
                        },
                        icon: Icon(
                          Icons.arrow_back,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                        tooltip: 'Back to Home',
                      ),
                    ),

                    // Header with logo
                    Container(
                      height: MediaQuery.of(context).size.height * 0.35,
                      padding: const EdgeInsets.only(top: 30.0),
                      child: FractionallySizedBox(
                        widthFactor: 0.9,
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            // Logo
                            const AnimatedImage(
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: FractionallySizedBox(
                                  heightFactor: 2.5,
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Align(
                                              alignment: Alignment.center,
                                              child: FractionallySizedBox(
                                                widthFactor: 5.0,
                                                child: Image(
                                                  image: AssetImage(
                                                      'assets/logo/logo.png'),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Welcome text
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: 0.5,
                                child: Column(
                                  children: [
                                    const Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(height: 32),
                                            Align(
                                              alignment: Alignment.bottomCenter,
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 20.0),
                                                child: FittedText(
                                                  child: Text(
                                                    "Welcome Back",
                                                    style: TextStyle(
                                                      fontSize: 37,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Align(
                                        alignment: Alignment.topCenter,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 30.0),
                                          child: FittedRichText(
                                            child: RichText(
                                              text: TextSpan(
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                ),
                                                text: "Login to your account",
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Phone number field
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 8.0),
                      child: TextFormField(
                        controller: _textFieldController,
                        keyboardType: TextInputType.phone,
                        maxLength: 15,
                        buildCounter: (BuildContext context,
                                {int? currentLength,
                                int? maxLength,
                                bool? isFocused}) =>
                            null,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Phone number cannot be empty";
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            mobileNo = value;
                          });
                        },
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 16.0, horizontal: 16.0),
                          border: OutlineInputBorder(),
                          hintText: 'Phone number',
                          prefixIcon: Icon(Icons.person),
                          hintStyle: TextStyle(color: Color(0xFFB71C1C)),
                        ),
                      ),
                    ),

                    // Password field
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 8.0),
                      child: TextFormField(
                        keyboardType: TextInputType.text,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Password can not be empty";
                          }
                          return null;
                        },
                        obscureText: !_isPasswordVisible,
                        onChanged: (value) {
                          setState(() {
                            password = value;
                          });
                        },
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 16.0, horizontal: 16.0),
                          border: const OutlineInputBorder(),
                          hintText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          hintStyle: const TextStyle(color: Color(0xFFB71C1C)),
                          // Add show/hide password button
                          suffixIcon: IconButton(
                            icon: Icon(
                              // Change the icon based on the password visibility state
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Theme.of(context).primaryColorDark,
                            ),
                            onPressed: () {
                              // Toggle the password visibility state
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                      ),
                    ),

                    // Remember me and Forgot password
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: rememberMe,
                                  onChanged: (value) {
                                    setState(() {
                                      rememberMe = value!;
                                    });
                                  },
                                ),
                                const Flexible(
                                  child: Text(
                                    "Remember me",
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Flexible(
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SignUpScreen(
                                        title: "Reset Password"),
                                  ),
                                );
                              },
                              child: const Text(
                                "Forgot Password?",
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Login button
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.75,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            _saveUserId(mobileNo, password);

                            if (await _controller.fetchLoginInfo(
                                mobileNo, password)) {
                              // Save biometric credentials if rememberMe is checked
                              if (rememberMe && isBiometricAvailable) {
                                // Check if this is the first time setting up fingerprint
                                bool isFirstTime = await _biometricService
                                    .isFirstTimeFingerprint();

                                // Save credentials regardless
                                await _biometricService
                                    .saveBiometricCredentials(
                                        mobileNo, password);

                                // Show fingerprint registration dialog for first-time login
                                if (mounted) {
                                  if (isFirstTime) {
                                    _showBiometricRegistrationDialog();
                                  } else {
                                    _navigateToHome();
                                  }
                                }
                              } else {
                                if (mounted) {
                                  _navigateToHome();
                                }
                              }
                            }
                          }
                        },
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // Biometric authentication option
                    FutureBuilder<bool>(
                      future: _biometricService.isBiometricAvailable(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const SizedBox.shrink();
                        }
                        if (snapshot.data == true) {
                          return Column(
                            children: [
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: () => _authenticateWithBiometrics(),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    BiometricIcon(
                                      size: 36,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Login with biometrics',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),

                    const SizedBox(height: 20),

                    // Sign up link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const FittedText(
                          child: Text("Don't have an account? "),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignUpScreen(
                                  title: AppConstants.registrationTitle,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            "Signup",
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

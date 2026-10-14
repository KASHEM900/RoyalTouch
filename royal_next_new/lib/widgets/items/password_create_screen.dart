import 'package:flutter/material.dart';
//import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/password_controller.dart';
import 'package:royal_next_app/helper/CustomColors.dart';
//import 'package:royal_next_app/shared/app_bar_custom.dart';

class PasswordCreateScreen extends StatefulWidget {
  final String serverKey;
  final String password;
  final String title;
  final String mobileNo;

  const PasswordCreateScreen(
      {super.key,
      required this.serverKey,
      required this.password,
      required this.title,
      required this.mobileNo});

  @override
  _PasswordCreateScreenState createState() => _PasswordCreateScreenState();
}

class _PasswordCreateScreenState extends State<PasswordCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _pass = TextEditingController();
  final TextEditingController _confirmPass = TextEditingController();
  final PasswordController _passwordController = Get.put(PasswordController());

  late bool _passwordVisible;
  late bool _passwordConfirmVisible;
  late String finalPassword;

  @override
  void initState() {
    _passwordVisible = false;
    _passwordConfirmVisible = false;
    super.initState();
  }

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
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    const SizedBox(
                      height: 16,
                    ),
                    Text(
                      "Create a New Password",
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(
                      height: 32,
                    ),
                    _buildPasswordRow(),
                    const SizedBox(
                      height: 16,
                    ),
                    _buildPasswordConfirmRow(),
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

  // Old for bacup perpus, Not used
  Widget _buildPasswordRow2() {
    String pattern = r'(^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$)';
    //print(" Pattern: " + pattern);
    RegExp regExp = RegExp(pattern);
    //print(regExp);
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: TextFormField(
        //enabled: !_controller.isLoading.value,
        controller: _pass,
        keyboardType: TextInputType.text,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        obscureText: !_passwordVisible,
        maxLength: 13,
        buildCounter: (BuildContext context,
                {int? currentLength, int? maxLength, bool? isFocused}) =>
            null,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Password can not be empty";
          } else if (!regExp.hasMatch(value)) {
            return 'Minimum eight characters, at least one letter and one number';
          }
          return null;
        },
        onChanged: (value) {
          setState(() {
            //phone = value;
          });
        },
        decoration: InputDecoration(
          errorMaxLines: 2,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(25)),
          ),
          hintText: 'Password',
          hintStyle: TextStyle(color: CustomColors.TextColor),
          suffixIcon: IconButton(
            icon: Icon(
              // Based on passwordVisible state choose the icon
              _passwordVisible ? Icons.visibility : Icons.visibility_off,
              color: Theme.of(context).primaryColorDark,
            ),
            onPressed: () {
              // Update the state i.e. toogle the state of passwordVisible variable
              setState(() {
                _passwordVisible = !_passwordVisible;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordRow() {
    final RegExp passwordRegex = RegExp(
      r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])[A-Za-z\d@$!%*#?&]{8,13}$',
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextFormField(
        controller: _pass,
        obscureText: !_passwordVisible,
        maxLength: 13,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        buildCounter:
            (_, {int? currentLength, int? maxLength, bool? isFocused}) => null,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Password cannot be empty';
          }

          if (!passwordRegex.hasMatch(value)) {
            return 'Min 8 chars, at least 1 letter, 1 number & 1 special character';
          }

          return null;
        },
        decoration: InputDecoration(
          hintText: 'Password',
          errorMaxLines: 2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _passwordVisible ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() {
                _passwordVisible = !_passwordVisible;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordConfirmRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: TextFormField(
        //enabled: !_controller.isLoading.value,
        controller: _confirmPass,
        keyboardType: TextInputType.text,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        obscureText: !_passwordConfirmVisible,
        maxLength: 13,
        buildCounter: (BuildContext context,
                {int? currentLength, int? maxLength, bool? isFocused}) =>
            null,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Confirm Password can not be empty";
          } else if (value != _pass.text) {
            return "Password Not Matched";
          } else {
            finalPassword = value;
          }
          return null;
        },
        onChanged: (value) {
          setState(() {
            //phone = value;
          });
        },
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(25)),
          ),
          hintText: 'Confirm Password',
          hintStyle: TextStyle(color: CustomColors.TextColor),
          suffixIcon: IconButton(
            icon: Icon(
              // Based on passwordVisible state choose the icon
              _passwordConfirmVisible ? Icons.visibility : Icons.visibility_off,
              color: Theme.of(context).primaryColorDark,
            ),
            onPressed: () {
              // Update the state i.e. toogle the state of passwordVisible variable
              setState(() {
                _passwordConfirmVisible = !_passwordConfirmVisible;
              });
            },
          ),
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
          child: Obx(() {
            if (_passwordController.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 4.0,
                  backgroundColor: Colors.blue[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                ),
                onPressed: () {
                  print(widget.title);
                  switch (widget.title) {
                    case AppConstants.registrationTitle:
                      _passwordController.setChangedPassword(
                          widget.mobileNo, finalPassword, widget.serverKey);
                      print("R1");
                      break;
                    case AppConstants.resetPasswordTitle:
                      _passwordController.setNewPassword(
                          widget.mobileNo, finalPassword, widget.serverKey);
                      print("R2");

                      break;
                  }
                },
                child: const Text(
                  "Submit",
                  style: TextStyle(
                    color: Colors.black,
                    letterSpacing: 1.5,
                    fontSize: 18,
                  ),
                ),
              );
            }
          }),
        ),
      ],
    );
  }
}

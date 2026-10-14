import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/login/home_page.dart';
import 'package:royal_next_app/widgets/login/login_page.dart';
import 'package:royal_next_app/widgets/login/signup_page.dart';
import 'package:provider/provider.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Scaffold(
        body: Stack(
          children: [
            BGAnimatedNotBlured(
              background: Theme.of(context).colorScheme.secondary,
              alignment: Alignment.topLeft,
            ),
            IndexedStack(
              index: context
                  .watch<LoginStageIndexProvider>()
                  .finance_app_login_stage_index,
              children: const <Widget>[
                HomePage(),
                LoginPage(),
                SignupPage(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

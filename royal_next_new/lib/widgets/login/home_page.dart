import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/animated_image.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/items/bo_registration.dart';
import 'package:royal_next_app/widgets/items/sign_up_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top logo + animation
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 30.0),
            child: FractionallySizedBox(
              widthFactor: .9,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: BGAnimatedNotBlured(
                      background: Theme.of(context).colorScheme.secondary,
                      alignment: Alignment.topLeft,
                    ),
                  ),
                  const AnimatedImage(
                    child: Column(
                      children: [
                        SizedBox(height: 30),
                        Expanded(
                          child: Align(
                            alignment: Alignment.center,
                            child: FractionallySizedBox(
                              widthFactor: 0.6,
                              child: Image(
                                image: AssetImage('assets/logo/logo.png'),
                              ),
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

        // Middle button: Open BO Account
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: FractionallySizedBox(
            widthFactor: 0.75,
            child: SizedBox(
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 58, 116, 216),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BORegistrationPage(
                          //title: AppConstants.registrationTitle,
                          ),
                    ),
                  );
                },
                child: const Text(
                  "Open BO Account",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Title + tagline + login/signup
        Expanded(
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: FittedText(
                      child: Text(
                        "Royal Capital",
                        style: GoogleFonts.signika(
                          textStyle: TextStyle(
                            fontSize: 50,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30.0),
                    child: FittedRichText(
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.signika(
                            textStyle: const TextStyle(
                              fontSize: 18,
                              color: Color(0xFFB71C1C),
                            ),
                          ),
                          text: "Leading Stockbroker in Bangladesh",
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Login + Signup buttons
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.75,
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30), // same as Signup
                            ),
                          ),
                          onPressed: () {
                            context
                                .read<LoginStageIndexProvider>()
                                .set_finance_app_login_stage_index(1);
                          },
                          child: const Text(
                            "Login",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FractionallySizedBox(
                      widthFactor: 0.75,
                      child: SizedBox(
                        height: 42,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 0.8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30), // same as Login
                            ),
                          ),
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
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),
            ],
          ),
        ),
      ],
    );
  }
}

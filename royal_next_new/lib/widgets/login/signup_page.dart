import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:provider/provider.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Column(
          children: [
            Expanded(
              flex: 2,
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
                            alignment: Alignment.topLeft),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: FractionallySizedBox(
                          heightFactor: 0.5,
                          child: Column(children: [
                            const Expanded(
                              flex: 2,
                              child: Center(
                                  child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 20.0),
                                      child: FittedText(
                                        child: Text(
                                          "Register",
                                          style: TextStyle(
                                            fontSize: 37,
                                            fontWeight: FontWeight.bold,
                                            // fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )),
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
                                                      .onSurface),
                                              text: "Create your account")),
                                    ),
                                  )),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: FractionallySizedBox(
                        widthFactor: 0.75,
                        child: TextField(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Username',
                            prefixIcon: Icon(Icons.person),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    Expanded(
                      child: FractionallySizedBox(
                        widthFactor: 0.75,
                        child: TextField(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Email address',
                            prefixIcon: Icon(Icons.email),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    Expanded(
                      child: FractionallySizedBox(
                        widthFactor: 0.75,
                        child: TextField(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Password',
                            prefixIcon: Icon(Icons.lock),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    Expanded(
                      child: FractionallySizedBox(
                        widthFactor: 0.75,
                        child: TextField(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Confirm Password',
                            prefixIcon: Icon(Icons.lock),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 16,
                    ),
                    Expanded(
                        child: Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.75,
                        child: FittedText(
                            child: Text(
                                "By registering, you are agreeing to our Terms of use and Privacy Policy.")),
                      ),
                    )),
                  ],
                )),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Expanded(
                            child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: 0.75,
                            child: SizedBox(
                              height:
                                  50 * MediaQuery.of(context).size.height / 925,
                              child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                  onPressed: () {
                                    context
                                        .read<LoginStageIndexProvider>()
                                        .set_finance_app_login_stage_index(1);
                                  },
                                  child: const Text(
                                    "Register",
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  )),
                            ),
                          ),
                        )),
                        Expanded(
                            child: Align(
                          alignment: Alignment.topCenter,
                          child: FractionallySizedBox(
                            widthFactor: 0.75,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const FittedText(
                                    child: Text("Already have an account? ")),
                                TextButton(
                                    onPressed: () {
                                      context
                                          .read<LoginStageIndexProvider>()
                                          .set_finance_app_login_stage_index(1);
                                    },
                                    child: FittedText(
                                      child: Text(
                                        "Login",
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                      ),
                                    )),
                              ],
                            ),
                          ),
                        ))
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

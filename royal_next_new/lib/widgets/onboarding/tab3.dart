import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/string_utils.dart';

class Tab3 extends StatelessWidget {
  const Tab3({
    super.key,
    required TabController tabController,
  }) : _tabController = tabController;

  final TabController _tabController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              const SizedBox.expand(
                // alignment: Alignment.center,
                child: Opacity(
                  opacity: 0.2,
                  child: Image(
                      fit: BoxFit.fill,
                      image: AssetImage('assets/onboarding/bg3.png')),
                ),
              ),
              SizedBox.expand(
                // alignment: Alignment.center,
                child: Image(
                    image: AssetImage(
                        context.watch<ThemeProvider>().theme_is_light
                            ? 'assets/onboarding/image3.png'
                            : 'assets/onboarding/image3_dark.png')),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.only(top: 30.0),
            child: FractionallySizedBox(
              widthFactor: 0.9,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    // child: BGAnimatedBlurred(
                    //     background: Theme.of(context).colorScheme.secondary,
                    //     alignment: Alignment.topCenter),
                  ),
                  Column(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Center(
                            child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TabPageSelector(
                              selectedColor:
                                  Theme.of(context).colorScheme.primary,
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.2),
                              borderStyle: BorderStyle.none,
                              indicatorSize: 10,
                              controller: _tabController,
                            ),
                            const SizedBox(
                              height: 32,
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: FittedText(
                                child: Text(
                                  "Unlock a world of possibilities!",
                                  style: GoogleFonts.aBeeZee(
                                    textStyle: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal),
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
                            child: FractionallySizedBox(
                              widthFactor: 0.7,
                              child: FittedRichText(
                                child: RichText(
                                  text: TextSpan(
                                      text:
                                          "Unlock a world of possibilities – swap assets effortlessly with our intuitive wallet feature.",
                                      style: GoogleFonts.aBeeZee(
                                        textStyle: TextStyle(
                                            fontSize: 15,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface),
                                      )),
                                ),
                              ),
                            )),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(
                flex: 1,
                child: Row(
                  children: [
                    Expanded(
                        child: Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.75,
                        child: SizedBox(
                          height: 50 * MediaQuery.of(context).size.height / 925,
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                              ),
                              onPressed: () {
                                Navigator.of(context).pushNamed('/home');
                              },
                              child: const Text(
                                "Get Started",
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              )),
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
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/string_utils.dart';

class Tab2 extends StatelessWidget {
  const Tab2({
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
                      image: AssetImage('assets/onboarding/bg2.png')),
                ),
              ),
              SizedBox.expand(
                // alignment: Alignment.center,
                child: Image(
                    image: AssetImage(
                        context.watch<ThemeProvider>().theme_is_light
                            ? 'assets/onboarding/image2.png'
                            : 'assets/onboarding/image2_dark.png')),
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
                                  "Stay ahead in the financial game!",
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
                                          "Stay ahead in the financial game – from breaking news to real-time stock and stock prices, we've got you covered.",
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
                              onPressed: () {},
                              child: const Text(
                                "Skip",
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              )),
                        ),
                      ),
                    )),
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
                                _tabController.animateTo(2);
                              },
                              child: const Text(
                                "Next",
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

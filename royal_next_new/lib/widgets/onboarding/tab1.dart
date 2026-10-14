import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:royal_next_app/utils/string_utils.dart';

class Tab1 extends StatelessWidget {
  const Tab1({
    super.key,
    required TabController tabController,
  }) : _tabController = tabController;

  final TabController _tabController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(
          flex: 3,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              SizedBox.expand(
                // alignment: Alignment.center,
                child: Opacity(
                  opacity: 0.2,
                  child: Image(
                      fit: BoxFit.fill,
                      image: AssetImage('assets/onboarding/bg1.png')),
                ),
              ),
              SizedBox.expand(
                // alignment: Alignment.center,
                child: Image(image: AssetImage('assets/onboarding/image1.png')),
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
                                  "Take control of your finances!",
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
                                          "Take control of your finances with ease – manage profiles, track stocks, and stay updated on stock prices.",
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
                                //Get.offAll(() => NewsSectionProvider());
                              },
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
                                _tabController.animateTo(1);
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

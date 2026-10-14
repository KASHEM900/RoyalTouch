import 'package:flutter/material.dart';
import 'package:royal_next_app/widgets/onboarding/tab1.dart';
import 'package:royal_next_app/widgets/onboarding/tab2.dart';
import 'package:royal_next_app/widgets/onboarding/tab3.dart';

/*
Sure, here are three one-liners for your onboarding screens:

"Take control of your finances with ease – manage profiles, track stocks, and stay updated on crypto prices."

"Stay ahead in the financial game – from breaking news to real-time stock and crypto prices, we've got you covered."

"Unlock a world of possibilities – buy, sell, and swap assets effortlessly with our intuitive wallet feature."
*/

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> with TickerProviderStateMixin {
  late TabController _tabController;
  @override
  void initState() {
    _tabController = TabController(length: 3, initialIndex: 0, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        body: TabBarView(
          controller: _tabController,
          children: <Widget>[
            Tab1(tabController: _tabController),
            Tab2(tabController: _tabController),
            Tab3(tabController: _tabController),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/controller/user_selection_controller.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_card.dart';
import 'package:royal_next_app/widgets/items/crypto_offstage_section.dart';
import 'package:royal_next_app/widgets/items/hot_deals_card.dart';
import 'package:royal_next_app/widgets/items/myItems.dart';
import 'package:royal_next_app/widgets/items/reports.dart';

class Page2 extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  Page2({super.key, required this.navigatorKey});

  @override
  State<Page2> createState() => _Page2State();
}

class _Page2State extends State<Page2> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CryptoFavoriteProvider(),
      child: Scaffold(
          body: Stack(
        children: [
          BGAnimatedNotBlured(
            background: Theme.of(context).colorScheme.background,
            alignment: Alignment.topLeft,
          ),
          CustomScrollView(
            slivers: [
              const SliverPersistentHeader(
                delegate: CryptoSliverAppBar(),
                pinned: true,
              ),
              const SliverToBoxAdapter(
                child: SizedBox(
                  height: 16,
                ),
              ),
              CryptoArea(
                navigatorKey: widget.navigatorKey,
              ),
            ],
          ),
        ],
      )),
    );
  }
}

class CryptoArea extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const CryptoArea({super.key, required this.navigatorKey});

  @override
  State<CryptoArea> createState() => _CryptoAreaState();
}

class _CryptoAreaState extends State<CryptoArea> {
  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        CryptoOffstgedSection(
          index: 0,
          section: Reports(
            //navigatorKey: widget.navigatorKey,
            navigatorKey: widget.navigatorKey,
            filter: ReportsSection.Portfolio,
            //item_type: NewsItemType.Regular,
          ),
        ),
        CryptoOffstgedSection(
          index: 1,
          section: Reports(
            //navigatorKey: widget.navigatorKey,
            navigatorKey: widget.navigatorKey,
            filter: ReportsSection.LivePortfolio,
            //item_type: NewsItemType.Regular,
          ),
        ),
        CryptoOffstgedSection(
          index: 2,
          section: Reports(
            //navigatorKey: widget.navigatorKey,
            navigatorKey: widget.navigatorKey,
            filter: ReportsSection.Ledger,
            //item_type: NewsItemType.Regular,
          ),
        ),
        CryptoOffstgedSection(
          index: 3,
          section: Reports(
            //navigatorKey: widget.navigatorKey,
            navigatorKey: widget.navigatorKey,
            filter: ReportsSection.Confirmation,
            //item_type: NewsItemType.Regular,
          ),
        ),
        CryptoOffstgedSection(
          index: 4,
          section: Reports(
            //navigatorKey: widget.navigatorKey,
            navigatorKey: widget.navigatorKey,
            filter: ReportsSection.ReceivePayment,
            //item_type: NewsItemType.Regular,
          ),
        ),
        CryptoOffstgedSection(
          index: 5,
          section: Reports(
            //navigatorKey: widget.navigatorKey,
            navigatorKey: widget.navigatorKey,
            filter: ReportsSection.PortfolioDetails,
            //item_type: NewsItemType.Regular,
          ),
        ),
      ],
    );
  }
}

class CryptoSliverAppBar extends SliverPersistentHeaderDelegate {
  const CryptoSliverAppBar();

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    double segemntButtonsOffset =
        (220 - shrinkOffset) > 0 ? (220 - shrinkOffset) : 0;
    double flexibleOffset = 0 - shrinkOffset;
    double topPadding = MediaQuery.of(context).padding.top + 16;
    double maxOpacityBG = 0.6;
    double minOpacityBG = 0.3;

    return Stack(
      children: [
        const BackgroundCard(
          // pageIndex: 1,
          // height: 295,
          // bgGradientOriginal: LinearGradient(
          //   colors: [
          //     Theme.of(context).colorScheme.secondary,
          //     Theme.of(context).colorScheme.secondary,
          //   ],
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          // ),
          // bgGradientAnimated: LinearGradient(
          //   colors: [
          //     Colors.deepPurple[600]!,
          //     Colors.deepPurple[200]!,
          //   ],
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          // ),
          // padding: const EdgeInsets.symmetric(horizontal: 6),
          padding: EdgeInsets.symmetric(horizontal: 6),
        ),
        Positioned(
          top: flexibleOffset,
          left: 0,
          right: 0,
          height: 250,
          child: AnimatedOpacity(
            opacity: ((maxExtent - shrinkOffset) / maxExtent) > 0.4
                ? ((maxExtent - shrinkOffset) / maxExtent)
                : 0,
            duration: const Duration(microseconds: 300),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0, top: 16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundImage: AssetImage(
                            'assets/avatars/Royal_Touch_App_Icon.jpg'),
                      ),
                      const SizedBox(
                        width: 16,
                      ),
                      Obx(() {
                        final controller = Get.find<UserSelectionController>();
                        return Text(
                          "${getGreeting()},\n${controller.selectedUserName.value} "
                          "(${controller.selectedUserCode.value})",
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6.0,
                      vertical: 16.0,
                    ),
                    child: Row(
                      children: [
                        const Expanded(child: MyItems()),
                        const SizedBox(
                          width: 14,
                        ),
                        Expanded(
                            child: HotDeals(
                          longVersion: true,
                          type: AssetType.Crypto,
                        )),
                      ],
                    ),
                  )),
            ]),
          ),
        ),
        Positioned(
          top: topPadding + segemntButtonsOffset,
          left: 0,
          right: 16,
          child: Container(
            child: Center(
              child: PreferredSize(
                  preferredSize: const Size.fromHeight(80),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(
                          bottom: 4, left: 0, right: 16, top: 4),
                      child: Center(
                        child: DefaultTabController(
                          length: 5,
                          child: TabBar(
                            onTap: (index) {
                              context
                                  .read<CryptoSectionProvider>()
                                  .set_finance_app_crypto_section(index);
                            },
                            unselectedLabelColor: calculateShade(
                                Theme.of(context).colorScheme.onSurface, 700),
                            labelColor: Theme.of(context).colorScheme.onPrimary,
                            indicatorSize: TabBarIndicatorSize.tab,
                            indicator: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                borderRadius: BorderRadius.circular(50)),
                            dividerColor: Colors.transparent,
                            isScrollable: true,
                            tabs: [
                              Container(
                                height: 40,
                                child: const Center(
                                    child:
                                        FittedText(child: Text("Portfolio"))),
                              ),
                              Container(
                                height: 40,
                                child: const Center(
                                    child: FittedText(
                                        child: Text("Live Portfolio"))),
                              ),
                              Container(
                                height: 40,
                                child: const Center(
                                    child: FittedText(child: Text("Ledger"))),
                              ),
                              Container(
                                height: 40,
                                child: const Center(
                                    child: FittedText(
                                        child: Text("Confirmation"))),
                              ),
                              Container(
                                height: 40,
                                child: const Center(
                                    child: FittedText(
                                        child: Text("Receive/Payment"))),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )),
            ),
          ),
        )
      ],
    );
  }

  @override
  double get maxExtent => 300;

  @override
  double get minExtent => 80;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      oldDelegate.maxExtent != maxExtent || oldDelegate.minExtent != minExtent;
}

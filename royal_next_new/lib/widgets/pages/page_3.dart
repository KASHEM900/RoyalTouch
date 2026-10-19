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
import 'package:royal_next_app/widgets/items/allHotItems.dart';
import 'package:royal_next_app/widgets/items/hot_deals_card.dart';
import 'package:royal_next_app/widgets/items/service.dart';
import 'package:royal_next_app/widgets/items/stock_offstage_section.dart';

class Page3 extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  Page3({super.key, required this.navigatorKey});

  @override
  State<Page3> createState() => _Page3State();
}

class _Page3State extends State<Page3> {
  @override
  void initState() {
    super.initState();
    // Initialization code here
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => StocksFavoriteProvider(),
      child: Scaffold(
          body: Stack(
        children: [
          BGAnimatedNotBlured(
            background: Theme.of(context).colorScheme.background,
            alignment: Alignment.topLeft,
          ),
          CustomScrollView(slivers: [
            const SliverPersistentHeader(
              delegate: StocksSliverAppBar(),
              pinned: true,
            ),
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 16,
              ),
            ),
            StocksArea(navigatorKey: widget.navigatorKey),
          ]),
        ],
      )),
    );
  }
}

class StocksArea extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const StocksArea({super.key, required this.navigatorKey});

  @override
  State<StocksArea> createState() => _StocksAreaState();
}

class _StocksAreaState extends State<StocksArea> {
  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        StocksOffstgedSection(
          index: 0,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.ApplyIPO,
          ),
        ),
        StocksOffstgedSection(
          index: 1,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.AddressUpdate,
          ),
        ),
        StocksOffstgedSection(
          index: 2,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.BankUpdate,
          ),
        ),
        StocksOffstgedSection(
          index: 3,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.MobileUpdate,
          ),
        ),
        StocksOffstgedSection(
          index: 4,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.EmailUpdate,
          ),
        ),
        StocksOffstgedSection(
          index: 5,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.ETINUpdate,
          ),
        ),
        StocksOffstgedSection(
          index: 6,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.NomineeUpdate,
          ),
        ),
        StocksOffstgedSection(
          index: 7,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.ApplyBulkIPO,
          ),
        ),
        StocksOffstgedSection(
          index: 8,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.IPOGenie,
          ),
        ),
        /*StocksOffstgedSection(
          index: 3,
          section: Service(
            navigatorKey: widget.navigatorKey,
            filter: ServiceSection.AppliedIPO,
          ),
        ),*/
      ],
    );
  }
}

class StocksSliverAppBar extends SliverPersistentHeaderDelegate {
  const StocksSliverAppBar();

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
          // pageIndex: 2,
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
          //     Colors.deepOrange[600]!,
          //     Colors.deepOrange[200]!,
          //   ],
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          // ),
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
                        Expanded(
                          // child: StocksFavoritesCard()
                          child: AllHotItems(),
                        ),
                        const SizedBox(
                          width: 14,
                        ),
                        Expanded(
                            child: HotDeals(
                          longVersion: true,
                          type: AssetType.Stock,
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
            // color: Colors.amber,
            child: Center(
              child: PreferredSize(
                  preferredSize: const Size.fromHeight(80),
                  child: Center(
                    child: Padding(
                        padding: const EdgeInsets.only(
                            bottom: 4, left: 0, right: 16, top: 4),
                        child: Center(
                          child: DefaultTabController(
                            length: 9,
                            child: TabBar(
                              onTap: (index) {
                                context
                                    .read<StocksSectionProvider>()
                                    .set_finance_app_stocks_section(index);
                              },
                              unselectedLabelColor: calculateShade(
                                  Theme.of(context).colorScheme.onSurface, 700),
                              labelColor:
                                  Theme.of(context).colorScheme.onPrimary,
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
                                          FittedText(child: Text("Apply IPO"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child:
                                          FittedText(child: Text("Address"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child: FittedText(child: Text("Bank"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child: FittedText(child: Text("Mobile"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child: FittedText(child: Text("Email"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child: FittedText(child: Text("E-TIN"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child:
                                          FittedText(child: Text("Nominee"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child: FittedText(
                                          child: Text("Apply Bulk IPO"))),
                                ),
                                Container(
                                  height: 40,
                                  child: const Center(
                                      child:
                                          FittedText(child: Text("IPO Genie"))),
                                ),
                                /*Container(
                                  height: 40,
                                  child: const Center(
                                      child: FittedText(
                                          child: Text("Applied IPO"))),
                                ),*/
                              ],
                            ),
                          ),
                        )),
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

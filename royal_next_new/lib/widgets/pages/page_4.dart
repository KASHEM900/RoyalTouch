import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/user_selection_controller.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_card.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/allLoseItems.dart';
import 'package:royal_next_app/widgets/items/hot_deals_card.dart';
import 'package:royal_next_app/widgets/items/wallet.dart';

class Page4 extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const Page4({
    super.key,
    required this.navigatorKey,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final pageBackground =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF3F6FA);
    return Scaffold(
        backgroundColor: pageBackground,
        body: Stack(
          children: [
            BGAnimatedNotBlured(
              background: pageBackground,
              alignment: Alignment.topLeft,
            ),
            CustomScrollView(slivers: [
              const SliverPersistentHeader(
                delegate: HomeSliverAppBar(),
                pinned: true,
              ),
              const SliverToBoxAdapter(
                child: SizedBox(
                  height: 16,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: Service(
                  navigatorKey: navigatorKey,
                ),
              )
            ]),
          ],
        ));
  }
}

class Service extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const Service({super.key, required this.navigatorKey});

  @override
  State<Service> createState() => _ServiceState();
}

class _ServiceState extends State<Service> {
  List<Widget> sections = [];
  @override
  void initState() {
    sections.addAll([
      OffstgedSection(
        index: 0,
        section: Wallet(
          navigatorKey: widget.navigatorKey,
          filter: WalletSection.OnlineDeposite,
          //item_type: NewsItemType.Regular,
        ),
      ),
      OffstgedSection(
        index: 1,
        section: Wallet(
          navigatorKey: widget.navigatorKey,
          filter: WalletSection.Withdraw,
          //item_type: NewsItemType.Regular,
        ),
      ),
      OffstgedSection(
        index: 2,
        section: Wallet(
          navigatorKey: widget.navigatorKey,
          filter: WalletSection.BulkWithdraw,
          //item_type: NewsItemType.Regular,
        ),
      ),
      OffstgedSection(
        index: 3,
        section: Wallet(
          navigatorKey: widget.navigatorKey,
          filter: WalletSection.RequisitionsStatus,
          //item_type: NewsItemType.Regular,
        ),
      ),
      OffstgedSection(
        index: 4,
        section: Wallet(
          navigatorKey: widget.navigatorKey,
          filter: WalletSection.CDBLPayment,
          //item_type: NewsItemType.Regular,
        ),
      ),
      OffstgedSection(
        index: 5,
        section: Wallet(
          navigatorKey: widget.navigatorKey,
          filter: WalletSection.PayCDBL,
          //item_type: NewsItemType.Regular,
        ),
      )
    ]);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return sections[
        context.watch<WaletServiceProvider>().finance_app_news1_section];
  }
}

class OffstgedSection extends StatelessWidget {
  final Widget section;
  final int index;
  const OffstgedSection(
      {super.key, required this.section, required this.index});
  @override
  Widget build(BuildContext context) {
    return SliverOffstage(
      offstage:
          context.watch<WaletServiceProvider>().finance_app_news1_section !=
              index,
      sliver: section,
    );
  }
}

class HomeSliverAppBar extends SliverPersistentHeaderDelegate {
  const HomeSliverAppBar();

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    double tabButtonsOffset =
        (250 - shrinkOffset) > 0 ? (250 - shrinkOffset) : 0;
    double flexibleOffset = 0 - shrinkOffset;
    double topPadding = MediaQuery.of(context).padding.top + 16;
    //double maxOpacityBG = 0.6;
    //double minOpacityBG = 0.3;

    return Stack(
      children: [
        const BackgroundCard(
          // pageIndex: 0,
          // height: 330,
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
          //     Colors.teal[700]!,
          //     Colors.teal[100]!,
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
          child: Opacity(
            opacity: ((maxExtent - shrinkOffset) / maxExtent) > 0.4
                ? ((maxExtent - shrinkOffset) / maxExtent)
                : 0,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.only(
                    top: 16,
                    left: 20,
                  ),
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
              const Expanded(
                  flex: 10,
                  child: Padding(
                    padding:
                        EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
                    child: Row(
                      children: [
                        Expanded(
                            child: HotDeals(
                          longVersion: false,
                        )),
                        SizedBox(
                          width: 14,
                        ),
                        Expanded(
                          //child: WalletBalanceCard()
                          child: AllLoseItems(longVersion: false),
                        ),
                      ],
                    ),
                  )),
            ]),
          ),
        ),
        Positioned(
          top: topPadding + tabButtonsOffset,
          left: 0,
          right: 16,
          child: Center(
            child: PreferredSize(
                preferredSize: const Size.fromHeight(80),
                child: Padding(
                  padding: const EdgeInsets.only(
                      bottom: 4, left: 2, right: 16, top: 4),
                  child: Center(
                    child: DefaultTabController(
                      length: 6,
                      child: TabBar(
                        onTap: (index) {
                          context
                              .read<WaletServiceProvider>()
                              .set_finance_app_news1_section(index);
                        },
                        unselectedLabelColor: calculateShade(
                            Theme.of(context).colorScheme.onSecondary, 675),
                        labelColor: Theme.of(context).colorScheme.onPrimary,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(50)),
                        dividerColor: Colors.transparent,
                        isScrollable: true,
                        tabs: const [
                          SizedBox(
                            height: 40,
                            child: Center(
                                child:
                                    FittedText(child: Text("Online Deposit"))),
                          ),
                          SizedBox(
                            height: 40,
                            child: Center(
                                child: FittedText(child: Text("Withdraw"))),
                          ),
                          SizedBox(
                            height: 40,
                            child: Center(
                                child:
                                    FittedText(child: Text("Bulk Withdraw"))),
                          ),
                          SizedBox(
                            height: 40,
                            child: Center(
                                child: FittedText(
                                    child: Text("Requisitions Status"))),
                          ),
                          SizedBox(
                            height: 40,
                            child: Center(
                                child: FittedText(
                                    child: Text("CDBL Payment Info"))),
                          ),
                          SizedBox(
                            height: 40,
                            child: Center(
                                child: FittedText(child: Text("Pay CDBL"))),
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          ),
        )
      ],
    );
  }

  @override
  double get maxExtent => 330;

  @override
  double get minExtent => 80;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      oldDelegate.maxExtent != maxExtent || oldDelegate.minExtent != minExtent;
}

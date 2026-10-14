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
import 'package:royal_next_app/widgets/items/balance_card.dart';
import 'package:royal_next_app/widgets/items/home.dart';
import 'package:royal_next_app/widgets/items/hot_deals_card.dart';

class Page1 extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const Page1({Key? key, required this.navigatorKey});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BGAnimatedNotBlured(
            background: Theme.of(context).colorScheme.background,
            alignment: Alignment.topLeft,
          ),
          CustomScrollView(
            slivers: [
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
                sliver: NewsArea(
                  navigatorKey: widget.navigatorKey,
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}

class NewsArea extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const NewsArea({Key? key, required this.navigatorKey});

  @override
  State<NewsArea> createState() => _NewsAreaState();
}

class _NewsAreaState extends State<NewsArea> {
  List<Widget> sections = [];

  @override
  void initState() {
    sections.addAll([
      OffstgedSection(
        index: 0,
        section: FilteredNewsList(
          navigatorKey: widget.navigatorKey,
          filter: HomeSection.CodeList,
          //item_type: NewsItemType.Regular,
        ),
      ),
      OffstgedSection(
        index: 1,
        section: FilteredNewsList(
          navigatorKey: widget.navigatorKey,
          filter: HomeSection.RclBankAccount,
        ),
      ),
      OffstgedSection(
        index: 2,
        section: FilteredNewsList(
          navigatorKey: widget.navigatorKey,
          filter: HomeSection.Acknowledgement,
          //item_type: NewsItemType.Regular,
        ),
      ),
      OffstgedSection(
        index: 3,
        section: FilteredNewsList(
          navigatorKey: widget.navigatorKey,
          filter: HomeSection.AppliedIPO,
          //item_type: NewsItemType.Regular,
        ),
      )
    ]);
    super.initState();
    futureBuilderKey = UniqueKey();
  }

  @override
  Widget build(BuildContext context) {
    return sections[
        context.watch<NewsSectionProvider>().finance_app_news_section];
  }
}

class OffstgedSection extends StatelessWidget {
  final Widget section;
  final int index;
  const OffstgedSection({Key? key, required this.section, required this.index});
  @override
  Widget build(BuildContext context) {
    return SliverOffstage(
      offstage: context.watch<NewsSectionProvider>().finance_app_news_section !=
          index,
      sliver: section,
    );
  }
}

UniqueKey futureBuilderKey = UniqueKey();

// A stateful widget that synchronizes the tab controller with the NewsSectionProvider
class SynchronizedTabBar extends StatefulWidget {
  const SynchronizedTabBar({Key? key}) : super(key: key);

  @override
  State<SynchronizedTabBar> createState() => _SynchronizedTabBarState();
}

class _SynchronizedTabBarState extends State<SynchronizedTabBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Initialize the tab controller with the current news section index
    final currentIndex =
        Provider.of<NewsSectionProvider>(context, listen: false)
            .finance_app_news_section;
    _tabController =
        TabController(length: 4, vsync: this, initialIndex: currentIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Update the tab controller when the news section index changes
    final currentIndex =
        Provider.of<NewsSectionProvider>(context).finance_app_news_section;
    if (_tabController.index != currentIndex) {
      _tabController.animateTo(currentIndex);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: _tabController,
      onTap: (index) {
        // Update the news section index when a tab is tapped
        Provider.of<NewsSectionProvider>(context, listen: false)
            .set_finance_app_news_section(index);
      },
      unselectedLabelColor:
          calculateShade(Theme.of(context).colorScheme.onSecondary, 675),
      labelColor: Theme.of(context).colorScheme.onPrimary,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(50),
      ),
      dividerColor: Colors.transparent,
      isScrollable: true,
      tabs: const [
        SizedBox(
          height: 40,
          child: Center(child: Text("Code List")),
        ),
        SizedBox(
          height: 40,
          child: Center(child: Text("Virtual Bank A/C")),
        ),
        SizedBox(
          height: 40,
          width: 150,
          child: Center(child: Text("Acknowledgement")),
        ),
        SizedBox(
          height: 40,
          child: Center(child: Text("Applied IPO")),
        ),
      ],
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

    return Stack(
      children: [
        const BackgroundCard(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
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
                          final controller =
                              Get.find<UserSelectionController>();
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
                  flex: 6,
                  child: Padding(
                    padding: EdgeInsets.only(left: 6.0, right: 6.0, top: 6.0),
                    child: Row(
                      children: [
                        Expanded(child: HotDeals(longVersion: false)),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(child: BalanceCard()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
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
                  child: SynchronizedTabBar(),
                ),
              ),
            ),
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

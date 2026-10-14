import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_card.dart';
import 'package:royal_next_app/widgets/content/assets.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/assets_item.dart';
import 'package:royal_next_app/widgets/items/balance_card.dart';
import 'package:royal_next_app/widgets/items/sections_card.dart';
import 'package:royal_next_app/widgets/items/wallet_middle_bar.dart';

class Page6 extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;

  const Page6({super.key, required this.navigatorKey});

  @override
  State<Page6> createState() => _Page6State();
}

class _Page6State extends State<Page6> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();

  void clear() {
    if (_listKey.currentState != null) {
      for (int i = 0; i < _listItems.length; i++) {
        _listKey.currentState!.removeItem(
          0,
          (context, animation) => Container(),
          duration: const Duration(milliseconds: 300),
        );
      }
    }
    _listItems.clear();
  }

  @override
  Widget build(BuildContext context) {
    clear();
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
              delegate: WalletSliverAppBar(),
              pinned: true,
            ),
            StreamBuilder<Object>(
                stream: context.read<AppState>().timedItem(
                    TabItem.Wallet, const Duration(milliseconds: 200), 7),
                builder: (context, snapshot) {
                  if (snapshot.data != null) {
                    var asset =
                        Asset.fromJson(snapshot.data! as Map<String, dynamic>);
                    _listItems
                        .add(AssetItem(idx: _listItems.length, asset: asset));
                    _listKey.currentState?.insertItem(_listItems.length - 1);
                  }
                  return _listItems.isEmpty
                      ? SliverToBoxAdapter(
                          child: Center(
                            child: SizedBox(
                              width: 50,
                              height: 50,
                              child: CustomCircularProgressIndicator(
                                logo: Image.asset('assets/logo/icon.png'),
                                strokeWidth: 4.0,
                                color1: Colors.blue,
                                color2: Colors.red,
                              ),
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.all(16.0),
                          sliver: SliverAnimatedList(
                            key: _listKey,
                            initialItemCount: _listItems.length,
                            itemBuilder: (context, index, animation) {
                              return FadeTransition(
                                opacity: CurvedAnimation(
                                  curve: Curves.easeIn,
                                  parent: animation,
                                ).drive((Tween<double>(
                                  begin: 0.0,
                                  end: 1.0,
                                ))),
                                child: _listItems[index],
                              );
                            },
                          ),
                        );
                }),
          ],
        ),
      ],
    ));
  }
}

class WalletSliverAppBar extends SliverPersistentHeaderDelegate {
  const WalletSliverAppBar();

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    double middleCardOffset =
        (220 - shrinkOffset) > 0 ? (220 - shrinkOffset) : 0;
    double flexibleOffset = 0 - shrinkOffset;
    double topPadding = MediaQuery.of(context).padding.top + 16;
    double maxOpacityBG = 0.6;
    double minOpacityBG = 0.3;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        const BackgroundCard(
          // pageIndex: 3,
          // height: 350,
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
          //     Colors.lightGreen[600]!,
          //     Colors.lightGreen[200]!,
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
            child: const SizedBox(
              height: 250,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 16.0,
                    bottom: 16.0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: BalanceCard(),
                      ),
                      SizedBox(
                        width: 14,
                      ),
                      Expanded(
                        child: SectionsCard(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: topPadding + middleCardOffset,
          left: 0,
          right: 6,
          child: const Padding(
              padding: EdgeInsets.only(left: 16, right: 16),
              child: WalletMiddleBar()),
        ),
        // Positioned(
        //   top: topPadding + buttonsOffset,
        //   left: 16,
        //   right: 16,
        //   child: Container(
        //     // color: Colors.amber,
        //     child: Center(
        //       child: SizedBox(
        //         height: 56,
        //         width: 300,
        //         child:
        //       ),
        //     ),
        //   ),
        // ),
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

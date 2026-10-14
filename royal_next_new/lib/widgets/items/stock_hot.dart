import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/stock_item.dart';

class StocskHot extends StatefulWidget {
  const StocskHot({
    super.key,
    required this.navigatorKey,
  });
  final GlobalKey<NavigatorState> navigatorKey;
  @override
  State<StocskHot> createState() => _StocskHotState();
}

class _StocskHotState extends State<StocskHot> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  final Map<String, Stock> _stocks = {};
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: context.read<AppState>().getAllItems(TabItem.Service),
        builder: (context, snapshot) {
          if (snapshot.data != null) {
            for (var item in snapshot.data as List<dynamic>) {
              var stock = Stock.fromJson(item as Map<String, dynamic>);
              _stocks[stock.code] = stock;
            }
          }
          return StreamBuilder<Object>(
              stream: context.read<AppState>().timedBestDeals(
                  const Duration(milliseconds: 5000),
                  100,
                  context.watch<ThemeProvider>().theme_is_light
                      ? null
                      : {
                          "AAPL",
                          "HPQ",
                          "UBER",
                          "SIE",
                          "HKG",
                          "NFLX",
                        }),
              builder: (context, snapshot) {
                List<MapEntry<String, double>>? bestDealsResult;
                if (snapshot.data != null) {
                  clear();
                  bestDealsResult =
                      snapshot.data as List<MapEntry<String, double>>;
                  for (var bestDeal in bestDealsResult) {
                    if (context
                        .read<AppState>()
                        .stocks
                        .contains(bestDeal.key)) {
                      var stock = _stocks[bestDeal.key];
                      var index = _listItems.length;
                      _listItems.add(StockItem(
                          section: "Hot",
                          idx: index,
                          navigatorKey: widget.navigatorKey,
                          stock: stock!));
                      _listKey.currentState?.insertItem(_listItems.length - 1);
                    }
                  }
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
                        padding: const EdgeInsets.only(
                          bottom: 16,
                          left: 16,
                          right: 16,
                        ),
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
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: _listItems[index],
                              ),
                            );
                          },
                        ),
                      );
              });
        });
  }

  void clear() {
    for (int i = 0; i < _listItems.length; i++) {
      _listKey.currentState!.removeItem(
        0,
        (context, animation) => Container(),
        duration: Duration(milliseconds: 300),
      );
    }
    _listItems.clear();
  }
}

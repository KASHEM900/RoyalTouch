import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/stock_item.dart';
import 'package:provider/provider.dart';

class StocksAll extends StatefulWidget {
  const StocksAll({
    super.key,
    required this.navigatorKey,
  });
  final GlobalKey<NavigatorState> navigatorKey;
  @override
  State<StocksAll> createState() => _StocksAllState();
}

class _StocksAllState extends State<StocksAll> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    clear();
    return StreamBuilder<Object>(
        stream: context.read<AppState>().timedItem(
            TabItem.Service,
            const Duration(milliseconds: 200),
            15,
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
          if (snapshot.data != null) {
            var stock = Stock.fromJson(snapshot.data! as Map<String, dynamic>);
            var index = _listItems.length;
            _listItems.add(StockItem(
              section: "All",
              idx: index,
              navigatorKey: widget.navigatorKey,
              stock: stock,
            ));
            _listKey.currentState?.insertItem(_listItems.length - 1);
          }
          return _listItems.isEmpty
              ?  SliverToBoxAdapter(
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
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: _listItems[index],
                        ),
                      );
                    },
                  ),
                );
        });
  }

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
}

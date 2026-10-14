import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/stock_item.dart';

class StocksFavorite extends StatefulWidget {
  const StocksFavorite({
    super.key,
    required this.navigatorKey,
  });
  final GlobalKey<NavigatorState> navigatorKey;
  @override
  State<StocksFavorite> createState() => _StocksFavoriteState();
}

class _StocksFavoriteState extends State<StocksFavorite> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  final Map<String, Stock> _stocks = {};
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: context.read<AppState>().getAllItems(TabItem.Service),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return SliverToBoxAdapter(
                child: Center(
                    child: CustomCircularProgressIndicator(
              logo: Image.asset('assets/logo/icon.png'),
              strokeWidth: 4.0,
              color1: Colors.blue,
              color2: Colors.red,
            )));
          }
          if (snapshot.data != null) {
            for (var item in snapshot.data as List<dynamic>) {
              var stock = Stock.fromJson(item as Map<String, dynamic>);
              _stocks[stock.code] = stock;
            }
          }
          return StreamBuilder<Object>(
              stream: context
                  .read<StocksFavoriteProvider>()
                  .listen_to_favorites_stocks()
                  .asBroadcastStream(),
              builder: (context, snapshot) {
                if (snapshot.data != null) {
                  clear();
                  for (String code in snapshot.data as List<String>) {
                    var index = _listItems.length;
                    _listItems.add(StockItem(
                        section: "Favorite",
                        idx: index,
                        navigatorKey: widget.navigatorKey,
                        stock: _stocks[code]!));
                    _listKey.currentState?.insertItem(_listItems.length - 1);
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

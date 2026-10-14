import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/assets_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/stock_mini_card.dart';

class StocksFavoritesCard extends StatefulWidget {
  const StocksFavoritesCard({
    super.key,
  });

  @override
  State<StocksFavoritesCard> createState() => _StocksFavoritesCardState();
}

class _StocksFavoritesCardState extends State<StocksFavoritesCard> {
  List<dynamic> items = [];
  Map<String, Stock> stocks = {};
  List<Stock> favorite_stocks = [];
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Object>(
        future: loadAsset(TabItem.Service),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return  Center(
                child: CustomCircularProgressIndicator(
              logo: Image.asset('assets/logo/icon.png'),
              strokeWidth: 4.0,
              color1: Colors.blue,
              color2: Colors.red,
            ));
          }
          if (snapshot.data != null) {
            final data = json.decode(snapshot.data! as String);
            items = (data["items"] as List<dynamic>);
            for (var item in items) {
              var stock = Stock.fromJson(item! as Map<String, dynamic>);
              stocks[stock.code] = stock;
            }
          }
          return StreamBuilder<Object>(
              stream: context
                  .read<StocksFavoriteProvider>()
                  .listen_to_favorites_stocks()
                  .asBroadcastStream(),
              builder: (context, snapshot) {
                if (snapshot.data != null) {
                  favorite_stocks.clear();
                  for (String code in snapshot.data as List<String>) {
                    favorite_stocks.add(stocks[code]!);
                  }
                }
                return DefaultTabController(
                    length: favorite_stocks.length,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: FittedText(
                              child: Text(
                                "Favorites",
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                    fontSize: 15,
                                    fontWeight: FontWeight.normal),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: favorite_stocks.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      FittedText(
                                          child: const Text(
                                              "Select Your Favorites")),
                                      SizedBox(
                                        height: 8,
                                      ),
                                      Icon(
                                        Icons.favorite,
                                        color: calculateShade(Colors.red, 700),
                                      ),
                                    ],
                                  ),
                                )
                              : TabBarView(
                                  children: favorite_stocks
                                      .map((s) => StockMiniCard(stock: s))
                                      .toList()),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: favorite_stocks.isEmpty
                                  ? Container()
                                  : TabPageSelector(
                                      selectedColor:
                                          Theme.of(context).colorScheme.primary,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withOpacity(0.2),
                                      borderStyle: BorderStyle.none,
                                      indicatorSize: 10,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ));
              });
        });
  }
}

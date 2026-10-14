import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/clientItemsController.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/market_instrument_panel.dart';

class MyItems extends StatefulWidget {
  final AssetType? type;
  const MyItems({
    super.key,
    this.type,
  });

  @override
  State<MyItems> createState() => _MyItemsState();
}

class _MyItemsState extends State<MyItems> {
  final ClientItemsController clientItemsController =
      Get.put(ClientItemsController());
  List<(DateTime, double)> points = [];

  @override
  void initState() {
    for (int i = 0; i < 10; i++) {
      points.add((DateTime.now(), 0));
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return context.watch<AppState>().is_market_ready
        ? StreamBuilder<Object>(
            stream: context
                .read<AppState>()
                .timedBestDeals(
                    const Duration(milliseconds: 5000),
                    500,
                    context.watch<ThemeProvider>().theme_is_light
                        ? null
                        : {
                            "AAPL",
                            "HPQ",
                            "UBER",
                            "SIE",
                            "HKG",
                            "NFLX",
                            ...context.read<AppState>().cryptos
                          })
                .asBroadcastStream(),
            builder: (context, snapshot) {
              List<MapEntry<String, double>>? bestDealsResult;
              List<(String, MapEntry<String, double>)> bestDeals = [];
              clientItemsController.fetchItemsByCode();
              final itemList = clientItemsController.itemByCodeInfo;
              itemList.shuffle();

              if (snapshot.data != null) {
                bestDealsResult =
                    snapshot.data as List<MapEntry<String, double>>;

                //print(marketStatController.indexInfo[0].idX_INDEX_ID);
                for (var bestDeal in bestDealsResult) {
                  if (widget.type != null) {
                    switch (widget.type!) {
                      case AssetType.Stock:
                        {
                          if (context
                              .read<AppState>()
                              .stocks
                              .contains(bestDeal.key)) {
                            bestDeals.add(
                              (AssetType.Stock.name, bestDeal),
                            );
                          }
                          break;
                        }
                      case AssetType.Crypto:
                        {
                          if (context
                              .read<AppState>()
                              .cryptos
                              .contains(bestDeal.key)) {
                            bestDeals.add(
                              (AssetType.Crypto.name, bestDeal),
                            );
                          }
                          break;
                        }
                    }
                  } else {
                    bestDeals.add((
                      context.read<AppState>().stocks.contains(bestDeal.key)
                          ? AssetType.Stock.name
                          : AssetType.Crypto.name,
                      bestDeal
                    ));
                  }
                }
              }
              return Column(
                children: [
                  Expanded(
                    flex: 4,
                    child: MarketInstrumentPanel(
                      title:
                          'MY INSTRUMENT (${AppConstants.sharedPreference.read('selectedUserCode')})',
                      icon: Icons.show_chart_rounded,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (itemList.length > 2)
                            for (var idx in itemList.take(3))
                              Deal(
                                itemCode: idx.mkistaT_INSTRUMENT_CODE,
                                lastTradePrice: idx.last_Trade_Price,
                                indexDeviation: (double.tryParse(
                                            idx.last_Trade_Price)! -
                                        double.tryParse(
                                            idx.mkistaT_YDAY_CLOSE_PRICE)!)
                                    .toStringAsFixed(2),
                              )
                          else if (itemList.isNotEmpty)
                            for (var idx in itemList)
                              Deal(
                                itemCode: idx.mkistaT_INSTRUMENT_CODE,
                                lastTradePrice: idx.last_Trade_Price,
                                indexDeviation: (double.tryParse(
                                            idx.last_Trade_Price)! -
                                        double.tryParse(
                                            idx.mkistaT_YDAY_CLOSE_PRICE)!)
                                    .toStringAsFixed(2),
                              )
                          else
                            Center(
                              child: CustomCircularProgressIndicator(
                                logo: Image.asset('assets/logo/icon.png'),
                                strokeWidth: 4.0,
                                color1: Colors.blue,
                                color2: Colors.red,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            })
        : CustomCircularProgressIndicator(
            logo: Image.asset('assets/logo/icon.png'),
            strokeWidth: 4.0,
            color1: Colors.blue,
            color2: Colors.red,
          );
  }
}

class Deal extends StatelessWidget {
//  final (String, MapEntry<String, double>) deal;
  final String itemCode;
  final String lastTradePrice;
  final String indexDeviation;
  const Deal({
    super.key,
    //  required this.deal,
    required this.itemCode,
    required this.lastTradePrice,
    required this.indexDeviation,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.only(left: 0.0, right: 0.0),
              decoration: const BoxDecoration(color: Colors.transparent
                  // gradient: LinearGradient(
                  //   colors: [Colors.amber.shade50, Colors.amber.shade300],
                  //   begin: Alignment.topCenter,
                  //   end: Alignment.bottomCenter,
                  // ),
                  ),
              child: Align(
                alignment: Alignment.center,
                child: SizedBox(
                  height: 27,
                  width: 38,
                  child: itemCode == AssetType.Stock.name
                      ? Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                // color: stock_color_map[deal.$2.key]!,
                                ),
                          ),
                          child: Center(
                            child: Text(
                              //deal.$2.key[0],
                              itemCode,
                              style: TextStyle(
                                fontSize: 8,
                                // color: stock_color_map[deal.$2.key]!,
                                //fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: //Icon(Icons.incomplete_circle,
                                Text(
                              double.tryParse(indexDeviation)! > 0
                                  ? '↑ $indexDeviation'
                                  : '↓ $indexDeviation',
                              // text: deal.$2.value > 0 ? '↑' : '↓',
                              // Icon(crypto_icons_map[deal.$2.key],
                              style: TextStyle(
                                fontSize: 10,
                                //fontWeight: FontWeight.bold,
                                color: (double.tryParse(indexDeviation)! >= 0
                                    ? Colors.green
                                    : Color.fromARGB(255, 165, 21, 10)),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.only(left: 4),
              // decoration: BoxDecoration(
              //   gradient: LinearGradient(
              //     colors: [Colors.amber.shade50, Colors.amber.shade300],
              //     begin: Alignment.topCenter,
              //     end: Alignment.bottomCenter,
              //   ),
              // ),
              child: Align(
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: FittedRichText(
                    child: RichText(
                      text: TextSpan(
                        //text: deal.$2.key,
                        text: itemCode,
                        style: TextStyle(
                            fontSize: 15,
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              // decoration: BoxDecoration(
              //   gradient: LinearGradient(
              //     colors: [Colors.amber.shade50, Colors.amber.shade300],
              //     begin: Alignment.topCenter,
              //     end: Alignment.bottomCenter,
              //   ),
              // ),
              child: Align(
                alignment: Alignment.center,
                child: FittedRichText(
                  child: RichText(
                    text: TextSpan(
                        // text: deal.$2.value > 0 ? '↑' : '↓',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          // color:
                          //  (deal.$2.value > 0 ? Colors.green : Colors.red),
                        ),
                        children: [
                          TextSpan(
                            text:
                                lastTradePrice, //" ${deal.$2.value.abs().toStringAsFixed(1)}%",
                            style: TextStyle(
                                fontSize: 15,
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.w500),
                          ),
                        ]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

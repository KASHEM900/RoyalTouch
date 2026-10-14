import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/charts_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/charts/charts.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class StockMiniCard extends StatefulWidget {
  final Stock stock;
  const StockMiniCard({
    super.key,
    required this.stock,
  });

  @override
  State<StockMiniCard> createState() => _StockMiniCardState();
}

class _StockMiniCardState extends State<StockMiniCard>
    with AutomaticKeepAliveClientMixin<StockMiniCard> {
  List<(DateTime, double)> points = [];

  @override
  void initState() {
    for (int i = 0; i < widget.stock.priceHistory.length; i++) {
      points.add((
        DateTime.parse(widget.stock.priceHistory[i].timestamp),
        widget.stock.priceHistory[i].price
      ));
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return context.watch<AppState>().is_market_ready
        ? StreamBuilder<Object>(
            stream: context
                .read<AppState>()
                .getMarketPriceListener(widget.stock.code)
                .asBroadcastStream(),
            builder: (context, snapshot) {
              double? newPrice;
              if (snapshot.data != null) {
                newPrice = snapshot.data as double;
                rotatePoints(points, newPrice);
              }
              return Container(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color:
                      calculateShade(stock_color_map[widget.stock.code]!, 600),
                ),
                child: Stack(
                  children: [
                    LineChart(
                      LineChartData(
                        lineTouchData: lineTouchData1,
                        gridData: gridData,
                        titlesData: titlesData1,
                        borderData: borderData,
                        lineBarsData:
                            getStockMiniBarData(widget.stock.code, points),
                        minX: 0,
                        maxX: getXAxisMax(points),
                        maxY: getYAxisMax(points) * 1.2,
                        minY: 0,
                      ),
                      duration: const Duration(milliseconds: 150), // Optional
                      curve: Curves.linear, // Optional
                    ),
                    Center(
                      child: IntrinsicWidth(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 1,
                                child: Align(
                                    alignment: Alignment.bottomLeft,
                                    child: Text(
                                      "${widget.stock.code} Price",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.normal,
                                          fontSize: 15,
                                          color: Colors.white),
                                    )),
                              ),
                              Expanded(
                                flex: 1,
                                child: newPrice != null
                                    ? Align(
                                        alignment: Alignment.topCenter,
                                        child: FittedRichText(
                                          child: RichText(
                                              text: TextSpan(
                                                  text: "\$ ",
                                                  style: TextStyle(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onPrimary,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                      fontSize: 24),
                                                  children: [
                                                TextSpan(
                                                  text: newPrice != null
                                                      ? add_commas(newPrice)
                                                      : "",
                                                  style: TextStyle(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onPrimary,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 24),
                                                ),
                                                const TextSpan(text: "."),
                                                TextSpan(
                                                  text: newPrice!
                                                      .toStringAsFixed(2)
                                                      .split(".")[1],
                                                  style: TextStyle(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onPrimary,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                      fontSize: 22),
                                                ),
                                              ])),
                                        ))
                                    : Center(
                                        child: SizedBox(
                                          height: 30,
                                          width: 30,
                                          child: CircularProgressIndicator(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary,
                                          ),
                                        ),
                                      ),
                              ),
                            ]),
                      ),
                    ),
                  ],
                ),
              );
            })
        : CustomCircularProgressIndicator(
            logo: Image.asset('assets/logo/icon.png'),
            strokeWidth: 4.0,
            color1: Colors.blue,
            color2: Colors.red,
          );
  }

  @override
  bool get wantKeepAlive => true;
}

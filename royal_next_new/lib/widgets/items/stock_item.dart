import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/routes/route_utils.dart';
import 'package:royal_next_app/utils/charts_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/charts/charts.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class StockItem extends StatefulWidget {
  final int idx;
  final String section;
  final GlobalKey<NavigatorState>? navigatorKey;
  final Stock stock;

  const StockItem(
      {super.key,
      required this.idx,
      this.navigatorKey,
      required this.stock,
      required this.section});

  @override
  State<StockItem> createState() => _StockItemState();
}

class _StockItemState extends State<StockItem> {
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
              double? newPoint;
              if (snapshot.data != null) {
                newPoint = snapshot.data as double;
                rotatePoints(points, newPoint);
              }
              return Hero(
                tag: stockImagHero + widget.idx.toString() + widget.section,
                child: Material(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(25),
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    height: 250,
                    child: Column(
                      children: [
                        Expanded(
                            flex: 3,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(left: 16.0, top: 16.0),
                              child: ListTile(
                                leading: SizedBox(
                                    width: 56,
                                    height: 56,
                                    child: context
                                            .watch<ThemeProvider>()
                                            .theme_is_light
                                        ? stock_icons_map[widget.stock.code]
                                        : get_inverted_image(
                                            widget.stock.code)),
                                title: FittedText(
                                  child: Text(
                                    widget.stock.code,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 19),
                                  ),
                                ),
                                subtitle: FittedText(
                                  child: Text(
                                    widget.stock.name,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontSize: 16),
                                  ),
                                ),
                                trailing: Container(
                                  margin: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          width: 1),
                                      borderRadius: BorderRadius.circular(14)),
                                  width: 76,
                                  height: 47,
                                  child: Center(
                                    child: RichText(
                                      text: TextSpan(
                                          text: context
                                                          .watch<AppState>()
                                                          .percentages[
                                                      widget.stock.code]! >
                                                  0
                                              ? '↑'
                                              : '↓',
                                          style: TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                            color: (context
                                                            .watch<AppState>()
                                                            .percentages[
                                                        widget.stock.code]! >
                                                    0
                                                ? Colors.green
                                                : Colors.red),
                                          ),
                                          children: [
                                            const TextSpan(text: ' '),
                                            TextSpan(
                                              text: context
                                                  .watch<AppState>()
                                                  .percentages[
                                                      widget.stock.code]!
                                                  .abs()
                                                  .toStringAsFixed(1),
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  fontSize: 15,
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                            TextSpan(
                                              text: "%",
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  fontSize: 15,
                                                  fontWeight:
                                                      FontWeight.normal),
                                            )
                                          ]),
                                    ),
                                  ),
                                ),
                              ),
                            )),
                        const SizedBox(
                          height: 16,
                        ),
                        Expanded(
                          flex: 4,
                          child: Stack(
                            children: [
                              Container(
                                constraints: const BoxConstraints.expand(),
                                child: LineChart(
                                  LineChartData(
                                    lineTouchData: lineTouchData1,
                                    gridData: gridData,
                                    titlesData: titlesData1,
                                    borderData: borderData,
                                    lineBarsData: getStockBarData(
                                        widget.stock, widget.idx, points),
                                    minX: 0,
                                    maxX: getXAxisMax(points),
                                    maxY: getYAxisMax(points) * 1.5,
                                    minY: 0,
                                  ),
                                  duration: const Duration(
                                      milliseconds: 150), // Optional
                                  curve: Curves.linear, // Optional
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(left: 16, bottom: 16),
                              child: ListTile(
                                title: FittedRichText(
                                  child: RichText(
                                    text: TextSpan(
                                      text: "\$ ",
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontWeight: FontWeight.normal,
                                          fontSize: 24),
                                      children: [
                                        TextSpan(
                                          text: add_commas(
                                              points[points.length - 1].$2),
                                          style: TextStyle(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 24),
                                        ),
                                        TextSpan(
                                          text:
                                              ".${points[points.length - 1].$2.toStringAsFixed(2).split(".")[1]}",
                                          style: TextStyle(
                                              color: calculateShade(
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  100),
                                              fontWeight: FontWeight.normal,
                                              fontSize: 21),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                trailing: (widget.navigatorKey != null)
                                    ? IntrinsicWidth(
                                        child: Row(
                                          children: [
                                            IconButton(
                                              onPressed: () {
                                                context
                                                    .read<
                                                        StocksFavoriteProvider>()
                                                    .toggle_favorite_stocks(
                                                        widget.stock.code);
                                              },
                                              icon: Icon(
                                                context
                                                        .watch<
                                                            StocksFavoriteProvider>()
                                                        .is_favorite_stocks(
                                                            widget.stock.code)
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color: context
                                                        .watch<
                                                            StocksFavoriteProvider>()
                                                        .is_favorite_stocks(
                                                            widget.stock.code)
                                                    ? calculateShade(
                                                        Colors.red, 650)
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () {},
                                              icon: Icon(
                                                Icons.wallet,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                widget
                                                    .navigatorKey!.currentState!
                                                    .push(createStockRoute(
                                                        widget.idx,
                                                        widget.stock));
                                              },
                                              icon: Icon(
                                                Icons.read_more,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : const SizedBox(
                                        width: 50,
                                        height: 50,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
}

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/routes/route_utils.dart';
import 'package:royal_next_app/utils/charts_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/charts/charts.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class CryptoItem extends StatefulWidget {
  final int idx;
  final String section;
  final GlobalKey<NavigatorState>? navigatorKey;
  final CryptoCurrency crypto;

  const CryptoItem(
      {super.key,
      required this.idx,
      this.navigatorKey,
      required this.crypto,
      required this.section});

  @override
  State<CryptoItem> createState() => _CryptoItemState();
}

class _CryptoItemState extends State<CryptoItem> {
  List<(DateTime, double)> points = [];

  @override
  void initState() {
    for (int i = 0; i < widget.crypto.priceHistory.length; i++) {
      points.add((
        DateTime.parse(widget.crypto.priceHistory[i].timestamp),
        widget.crypto.priceHistory[i].price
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
                .getMarketPriceListener(widget.crypto.code)
                .asBroadcastStream(),
            builder: (context, snapshot) {
              double? newPoint;
              if (snapshot.data != null) {
                newPoint = snapshot.data as double;
                rotatePoints(points, newPoint);
              }
              return Hero(
                  tag: cryptoImagHero + widget.idx.toString() + widget.section,
                  child: Material(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(25),
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      height: 250,
                      child: Column(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Row(children: [
                              Expanded(
                                child: Center(
                                  child: FittedRichText(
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
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: Container(
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            width: 1),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          top: 8,
                                          bottom: 8,
                                          left: 12,
                                          right: 12),
                                      child: RichText(
                                          text: TextSpan(children: [
                                        TextSpan(
                                          text: context
                                                          .watch<AppState>()
                                                          .percentages[
                                                      widget.crypto.code]! >
                                                  0
                                              ? '↑'
                                              : '↓',
                                          style: TextStyle(
                                              color: (context
                                                              .watch<AppState>()
                                                              .percentages[
                                                          widget.crypto.code]! >
                                                      0
                                                  ? Colors.green
                                                  : Colors.red),
                                              fontWeight: FontWeight.normal,
                                              fontSize: 19),
                                        ),
                                        TextSpan(
                                          text: " \$ ",
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            fontSize: 15,
                                          ),
                                        ),
                                        TextSpan(
                                          text: add_commas_2_fixed((context
                                                      .watch<AppState>()
                                                      .percentages[
                                                          widget.crypto.code]!
                                                      .abs() /
                                                  100) *
                                              context
                                                  .watch<AppState>()
                                                  .market[widget.crypto.code]!),
                                          style: TextStyle(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                              fontSize: 15,
                                              fontWeight: FontWeight.normal),
                                        ),
                                      ])),
                                    ),
                                  ),
                                ),
                              ),
                            ]),
                          ),
                          Expanded(
                            flex: 5,
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary),
                                  constraints: const BoxConstraints.expand(),
                                  child: Material(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      child: LineChart(
                                        LineChartData(
                                          lineTouchData: lineTouchData1,
                                          gridData: gridData,
                                          titlesData: titlesData1,
                                          borderData: borderData,
                                          lineBarsData: getCryptoBarData(
                                              widget.crypto,
                                              widget.idx,
                                              points),
                                          minX: 0,
                                          maxX: getXAxisMax(points),
                                          maxY: getYAxisMax(points) * 1.2,
                                          minY: 0,
                                        ),
                                        duration: const Duration(
                                            milliseconds: 150), // Optional
                                        curve: Curves.linear, // Optional
                                      )),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: Container(
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(25),
                                    bottomRight: Radius.circular(25)),
                              ),
                              child: Center(
                                child: Material(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                  child: ListTile(
                                    leading: Icon(
                                      crypto_icons_map[widget.crypto.code],
                                      size: 50,
                                      color: calculateShade(
                                              crypto_color_map[
                                                  widget.crypto.code]!,
                                              750)
                                          .withOpacity(0.9),
                                    ),
                                    title: FittedRichText(
                                      child: RichText(
                                        text: TextSpan(
                                            text: widget.crypto.code,
                                            style: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .surface,
                                                fontSize: 19,
                                                fontWeight: FontWeight.bold),
                                            children: [
                                              const TextSpan(text: ' '),
                                              TextSpan(
                                                  text: context
                                                                  .watch<AppState>()
                                                                  .percentages[
                                                              widget.crypto
                                                                  .code]! >
                                                          0
                                                      ? '↑'
                                                      : '↓',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 21,
                                                      color: (context
                                                                      .watch<
                                                                          AppState>()
                                                                      .percentages[
                                                                  widget.crypto
                                                                      .code]! >
                                                              0
                                                          ? Colors.green
                                                          : Colors.red)),
                                                  children: [
                                                    TextSpan(
                                                      text: ' ',
                                                      style: TextStyle(
                                                          color: calculateShade(
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSecondary,
                                                              200),
                                                          fontSize: 18,
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                    TextSpan(
                                                      text: context
                                                          .watch<AppState>()
                                                          .percentages[widget
                                                              .crypto.code]!
                                                          .abs()
                                                          .toStringAsFixed(1),
                                                      style: TextStyle(
                                                          fontSize: 18,
                                                          color: calculateShade(
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSecondary,
                                                              200),
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                    TextSpan(
                                                      text: "%",
                                                      style: TextStyle(
                                                          color: calculateShade(
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSecondary,
                                                              200),
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ]),
                                            ]),
                                      ),
                                    ),
                                    subtitle: FittedText(
                                      child: Text(
                                        widget.crypto.name,
                                        style: TextStyle(
                                            color: calculateShade(
                                                Theme.of(context)
                                                    .colorScheme
                                                    .onSecondary,
                                                200),
                                            fontSize: 16),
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
                                                            CryptoFavoriteProvider>()
                                                        .toggle_favorite_cryptos(
                                                            widget.crypto.code);
                                                  },
                                                  icon: Icon(
                                                    context
                                                            .watch<
                                                                CryptoFavoriteProvider>()
                                                            .is_favorite_cryptos(
                                                                widget.crypto
                                                                    .code)
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    color: context
                                                            .watch<
                                                                CryptoFavoriteProvider>()
                                                            .is_favorite_cryptos(
                                                                widget.crypto
                                                                    .code)
                                                        ? calculateShade(
                                                            Colors.red, 700)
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
                                                    widget.navigatorKey!
                                                        .currentState!
                                                        .push(createCryptoRoute(
                                                            widget.idx,
                                                            widget.crypto));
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
                          ),
                        ],
                      ),
                    ),
                  ));
            })
        : CustomCircularProgressIndicator(
            logo: Image.asset('assets/logo/icon.png'),
            strokeWidth: 4.0,
            color1: Colors.blue,
            color2: Colors.red,
          );
  }
}

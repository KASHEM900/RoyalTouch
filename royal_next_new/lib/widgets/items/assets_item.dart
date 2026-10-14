import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/charts_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/charts/charts.dart';
import 'package:royal_next_app/widgets/content/assets.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/forms/buy_form.dart';
import 'package:royal_next_app/widgets/items/forms/sell_form.dart';
import 'package:royal_next_app/widgets/items/forms/swap_form.dart';
import 'package:provider/provider.dart';

class AssetItem extends StatefulWidget {
  final int idx;
  final Asset asset;
  const AssetItem({super.key, required this.idx, required this.asset});

  @override
  State<AssetItem> createState() => _AssetItemState();
}

class _AssetItemState extends State<AssetItem> {
  List<(DateTime, double)> points = [];
  double purchasePrice = 0;
  @override
  void initState() {
    for (int i = 0; i < widget.asset.priceHistory.length; i++) {
      points.add((
        DateTime.parse(widget.asset.priceHistory[i].timestamp),
        widget.asset.priceHistory[i].price
      ));
    }
    purchasePrice = points[points.length - 1].$2;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return context.watch<AppState>().is_market_ready
        ? StreamBuilder<Object>(
            stream: context
                .read<AppState>()
                .getMarketPriceListener(widget.asset.code)
                .asBroadcastStream(),
            builder: (context, snapshot) {
              double marketPrice = purchasePrice;
              if (snapshot.data != null) {
                marketPrice = snapshot.data as double;
                rotatePoints(points, marketPrice);
              }
              return Container(
                height: 175,
                margin: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: Theme.of(context).colorScheme.secondary,
                ),
                clipBehavior: Clip.hardEdge,
                child: Column(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: ListTile(
                              leading: SizedBox(
                                height: 40,
                                width: 40,
                                child: widget.asset.type == AssetType.Stock.name
                                    ? context
                                            .watch<ThemeProvider>()
                                            .theme_is_light
                                        ? stock_icons_map[widget.asset.code]
                                        : get_inverted_image(widget.asset.code)
                                    : Icon(
                                        crypto_icons_map[widget.asset.code],
                                        size: 40,
                                        color: calculateShade(
                                                crypto_color_map[
                                                    widget.asset.code]!,
                                                750)
                                            .withOpacity(0.9),
                                      ),
                              ),
                              title: FittedText(
                                child: Text(
                                  widget.asset.name,
                                  style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              subtitle: FittedRichText(
                                child: RichText(
                                  text: TextSpan(
                                      text:
                                          context.watch<AppState>().percentages[
                                                      widget.asset.code]! >
                                                  0
                                              ? '↑'
                                              : '↓',
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: (context
                                                        .watch<AppState>()
                                                        .percentages[
                                                    widget.asset.code]! >
                                                0
                                            ? Colors.green
                                            : Colors.red),
                                      ),
                                      children: [
                                        TextSpan(
                                          text: ' (',
                                          style: TextStyle(
                                              color: calculateShade(
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  100),
                                              fontSize: 16,
                                              fontWeight: FontWeight.normal),
                                        ),
                                        TextSpan(
                                          text: context
                                              .watch<AppState>()
                                              .percentages[widget.asset.code]!
                                              .abs()
                                              .toStringAsFixed(1),
                                          style: TextStyle(
                                              color: calculateShade(
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  100),
                                              fontSize: 16,
                                              fontWeight: FontWeight.normal),
                                        ),
                                        TextSpan(
                                          text: "%",
                                          style: TextStyle(
                                              color: calculateShade(
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  100),
                                              fontSize: 16,
                                              fontWeight: FontWeight.normal),
                                        ),
                                        TextSpan(
                                          text: ')',
                                          style: TextStyle(
                                              color: calculateShade(
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  100),
                                              fontSize: 16,
                                              fontWeight: FontWeight.normal),
                                        ),
                                      ]),
                                ),
                              ),
                              trailing: PopupMenuOptions(
                                code: widget.asset.code,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: IntrinsicWidth(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Align(
                                          alignment: Alignment.bottomLeft,
                                          child: FittedRichText(
                                            child: RichText(
                                              text: TextSpan(
                                                text: add_commas(
                                                    widget.asset.amount),
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSecondary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 19,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        ".${add_commas_2_fixed(widget.asset.amount).split(".")[1]}",
                                                    style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface,
                                                        fontWeight:
                                                            FontWeight.normal,
                                                        fontSize: 17),
                                                  ),
                                                  const TextSpan(text: ' '),
                                                  TextSpan(
                                                    text: widget.asset.code,
                                                    style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface,
                                                        fontWeight:
                                                            FontWeight.normal,
                                                        fontSize: 17),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 4,
                                        ),
                                        Align(
                                          alignment: Alignment.topLeft,
                                          child: FittedRichText(
                                            child: RichText(
                                              text: TextSpan(
                                                text: "\$ ",
                                                style: TextStyle(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSecondary,
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    fontSize: 19),
                                                children: [
                                                  TextSpan(
                                                    text: add_commas(
                                                        widget.asset.amount *
                                                            marketPrice),
                                                    style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSecondary,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 19),
                                                  ),
                                                  TextSpan(
                                                    text:
                                                        ".${add_commas_2_fixed(widget.asset.amount * marketPrice).split(".")[1]}",
                                                    style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface,
                                                        fontWeight:
                                                            FontWeight.normal,
                                                        fontSize: 17),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: LineChart(
                              LineChartData(
                                lineTouchData: lineTouchData1,
                                gridData: gridData,
                                titlesData: titlesData1,
                                borderData: borderData,
                                lineBarsData:
                                    getAssetBarData(widget.asset, points),
                                minX: 0,
                                maxX: getXAxisMax(points),
                                maxY: getYAxisMax(points) * 1.2,
                                minY: 0,
                              ),
                              duration:
                                  const Duration(milliseconds: 150), // Optional
                              curve: Curves.linear, // Optional
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            })
        :  CustomCircularProgressIndicator(
            logo: Image.asset('assets/logo/icon.png'),
            strokeWidth: 4.0,
            color1: Colors.blue,
            color2: Colors.red,
          );
  }
}

// This is the type used by the popup menu below.
enum OptionsItem { Buy, Sell, Swap }

class PopupMenuOptions extends StatefulWidget {
  final String code;
  const PopupMenuOptions({super.key, required this.code});

  @override
  State<PopupMenuOptions> createState() => _PopupMenuOptionsState();
}

class _PopupMenuOptionsState extends State<PopupMenuOptions> {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<OptionsItem>(
      color: Theme.of(context).colorScheme.secondary,
      iconColor: Theme.of(context).colorScheme.onSurface,
      // Callback that sets the selected popup menu item.
      onSelected: (OptionsItem item) {
        switch (item) {
          case OptionsItem.Buy:
            {
              showModalBottomSheet<void>(
                context: context,
                builder: (BuildContext context) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.75,
                    color: Theme.of(context).colorScheme.secondary,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Expanded(
                              child: BuyForm(
                            selected: widget.code,
                          )),
                        ],
                      ),
                    ),
                  );
                },
              );
              break;
            }
          case OptionsItem.Sell:
            {
              showModalBottomSheet<void>(
                context: context,
                builder: (BuildContext context) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.75,
                    color: Theme.of(context).colorScheme.secondary,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Expanded(
                              child: SellForm(
                            selected: widget.code,
                          )),
                        ],
                      ),
                    ),
                  );
                },
              );
              break;
            }
          case OptionsItem.Swap:
            {
              showModalBottomSheet<void>(
                context: context,
                builder: (BuildContext context) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.75,
                    color: Theme.of(context).colorScheme.secondary,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Expanded(
                              child: SwapForm(
                            selected: widget.code,
                          )),
                        ],
                      ),
                    ),
                  );
                },
              );
              break;
            }
        }
        ;
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<OptionsItem>>[
        const PopupMenuItem<OptionsItem>(
          value: OptionsItem.Buy,
          child: Text('Buy'),
        ),
        const PopupMenuItem<OptionsItem>(
          value: OptionsItem.Sell,
          child: Text('Sell'),
        ),
        const PopupMenuItem<OptionsItem>(
          value: OptionsItem.Swap,
          child: Text('Swap'),
        ),
      ],
    );
  }
}

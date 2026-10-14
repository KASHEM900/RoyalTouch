import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/assets.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class SectionsCard extends StatefulWidget {
  const SectionsCard({super.key});

  @override
  State<SectionsCard> createState() => _SectionsCardState();
}

class _SectionsCardState extends State<SectionsCard> {
  final _listAssets = <Asset>{};
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Object>(
        stream: context
            .read<AppState>()
            .timedBalance(Duration(milliseconds: 5000), 500),
        builder: (context, snapshot) {
          double crypto_total = 0.0;
          double stocks_total = 0.0;
          if (snapshot.data != null) {
            for (var asset in _listAssets) {
              if (context.read<AppState>().stocks.contains(asset.code)) {
                stocks_total +=
                    asset.amount * context.read<AppState>().market[asset.code]!;
              }
              if (context.read<AppState>().cryptos.contains(asset.code)) {
                crypto_total +=
                    asset.amount * context.read<AppState>().market[asset.code]!;
              }
            }
          }
          return FutureBuilder(
              future: context.read<AppState>().getAllItems(TabItem.Wallet),
              builder: (context, snapshot) {
                if (snapshot.data == null) {
                  return Center(
                      child: CustomCircularProgressIndicator(
                    logo: Image.asset('assets/logo/icon.png'),
                    strokeWidth: 4.0,
                    color1: Colors.blue,
                    color2: Colors.red,
                  ));
                }
                _listAssets.clear();
                for (var asset in snapshot.data as List<dynamic>) {
                  _listAssets
                      .add(Asset.fromJson(asset as Map<String, dynamic>));
                }
                return Column(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: FittedText(
                          child: Text(
                            "Ratio",
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 15,
                                fontWeight: FontWeight.normal),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Container(
                        margin: EdgeInsets.all(4),
                        padding: EdgeInsets.all(16),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: Colors.lightGreen.lighten(15),
                          // gradient: LinearGradient(
                          //   colors: [
                          //     Colors.lightGreen[400]!,
                          //     Colors.lightGreen[700]!,
                          //   ],
                          //   begin: Alignment.topLeft,
                          //   end: Alignment.bottomRight,
                          // ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: snapshot.data == null
                            ? const Center(
                                child: CircularProgressIndicator(
                                color: Colors.white,
                              ))
                            : BarChart(
                                BarChartData(
                                  barTouchData: barTouchData,
                                  titlesData: titlesData,
                                  borderData: borderData,
                                  barGroups:
                                      getBarGroups(crypto_total, stocks_total),
                                  gridData: const FlGridData(show: false),
                                  alignment: BarChartAlignment.spaceAround,
                                  maxY: max(crypto_total, stocks_total) * 1.5,
                                ),
                              ),
                      ),
                    ),
                  ],
                );
              });
        });
  }

  BarTouchData get barTouchData => BarTouchData(
        enabled: false,
        touchTooltipData: BarTouchTooltipData(
          tooltipBgColor: Colors.transparent,
          tooltipPadding: EdgeInsets.zero,
          tooltipMargin: 4,
          getTooltipItem: (
            BarChartGroupData group,
            int groupIndex,
            BarChartRodData rod,
            int rodIndex,
          ) {
            return BarTooltipItem(
              "\$ ${add_commas_1_fixed(rod.toY)}",
              const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.normal,
              ),
            );
          },
        ),
      );

  Widget getIcon(double value, TitleMeta meta) {
    IconData iconData;
    switch (value.toInt()) {
      case 0:
        iconData = Icons.currency_bitcoin;
        break;
      case 1:
        iconData = Icons.show_chart;
        break;
      default:
        iconData = Icons.abc;
        break;
    }
    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 12,
      child: Icon(
        iconData,
        color: Colors.white,
      ),
    );
  }

  FlTitlesData get titlesData => FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 35,
            getTitlesWidget: getIcon,
          ),
        ),
        leftTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      );

  FlBorderData get borderData => FlBorderData(
        show: false,
      );

  LinearGradient get _barsGradient => LinearGradient(
        colors: [
          Colors.white.darken(10),
          Colors.lightGreen.lighten(40),
        ],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      );

  List<BarChartGroupData> getBarGroups(
          double crypto_total, double stocks_total) =>
      [
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: crypto_total,
              gradient: _barsGradient,
            )
          ],
          showingTooltipIndicators: [0],
        ),
        BarChartGroupData(
          x: 1,
          barRods: [
            BarChartRodData(
              toY: stocks_total,
              gradient: _barsGradient,
            )
          ],
          showingTooltipIndicators: [0],
        ),
      ];
}

class BarChartSample3 extends StatefulWidget {
  const BarChartSample3({super.key});

  @override
  State<StatefulWidget> createState() => BarChartSample3State();
}

class BarChartSample3State extends State<BarChartSample3> {
  @override
  Widget build(BuildContext context) {
    return const AspectRatio(
      aspectRatio: 1.6,
      child: SectionsCard(),
    );
  }
}

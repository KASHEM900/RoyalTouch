import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/controller/marketStatController.dart';
import 'package:royal_next_app/helper/CustomColors.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/charts_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/charts/charts.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({
    super.key,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  List<(DateTime, double)> points = [];

  final MarketStatController marketStatController =
      Get.put(MarketStatController());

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
                .timedBalance(const Duration(milliseconds: 5000), 500)
                .asBroadcastStream(),
            builder: (context, snapshot) {
              double? balance;
              marketStatController.fetchMarketVolumeInfo();
              var marketVolume = double.tryParse(
                  marketStatController.volumeInfo.trD_TOTAL_VALUE);
              // marketVolume = (marketVolume! / 10);
              if (snapshot.data != null) {
                balance = snapshot.data as double;
                // balance = 0;
                rotatePoints(points, balance);
              }
              return Container(
                margin: const EdgeInsets.all(4),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: CustomColors.PrimaryColorDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Stack(
                  children: [
                    LineChart(
                      LineChartData(
                        lineTouchData: lineTouchData1,
                        gridData: gridData,
                        titlesData: titlesData1,
                        borderData: borderData,
                        lineBarsData: getWalletBarData(points),
                        minX: 0,
                        maxX: getXAxisMax(points),
                        maxY: getYAxisMax(points) + 5000,
                        minY: 0,
                      ),
                      duration: const Duration(milliseconds: 150), // Optional
                      curve: Curves.linear, // Optional
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'TOTAL DSE VALUE (CR)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                letterSpacing: 1,
                                color:
                                    Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (balance != null)
                              FittedRichText(
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    text: 'Tk. ',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 22,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: add_commas((marketVolume ?? 0) /
                                            10), //add_commas(balance),
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 22,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              SizedBox(
                                height: 30,
                                width: 30,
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
                ),
              );
            })
        : SizedBox(
            height: 30,
            width: 30,
            child: CustomCircularProgressIndicator(
              logo: Image.asset('assets/logo/icon.png'),
              strokeWidth: 4.0,
              color1: Colors.blue,
              color2: Colors.red,
            ),
          );
  }
}

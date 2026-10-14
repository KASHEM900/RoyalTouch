import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/marketStatController.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/charts_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/charts/charts.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class WalletBalanceCard extends StatefulWidget {
  const WalletBalanceCard({
    super.key,
  });

  @override
  State<WalletBalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<WalletBalanceCard> {
  List<(DateTime, double)> points = [];

  final MarketStatController marketStatController =
      Get.put(MarketStatController());

  //final UserCodes user = AppConstants.sharedPreference.read('selectedUser');
  UserCodes userBlc = AppConstants.sharedPreference.read('selectedUser');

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
                margin: EdgeInsets.all(4),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: calculateShade(AppColors.contentColorBlue, 700),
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
                      child: IntrinsicWidth(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 1,
                                child: Align(
                                  alignment: Alignment.bottomLeft,
                                  child: Text(
                                      " Ledger: ${userBlc.ledgerBal.toString()}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: (double.tryParse(
                                                    userBlc.ledgerBal)! >=
                                                0
                                            ? Colors.white
                                            : Colors.red[400]),
                                      )),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: balance != null
                                    ? Align(
                                        alignment: Alignment.topCenter,
                                        child: FittedRichText(
                                          child: RichText(
                                              text: TextSpan(
                                                  text:
                                                      "Matured: ${userBlc.matureBal.toString()}",
                                                  style: TextStyle(
                                                      color: (double.tryParse(
                                                                  userBlc
                                                                      .matureBal)! >=
                                                              0
                                                          ? Colors.white
                                                          : Colors.red[400]),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16),
                                                  children: [
                                                //  const TextSpan(text: "."),
                                              ])),
                                        ))
                                    : Center(
                                        child: SizedBox(
                                          height: 30,
                                          width: 30,
                                          child:
                                              CustomCircularProgressIndicator(
                                            logo: Image.asset(
                                                'assets/logo/icon.png'),
                                            strokeWidth: 4.0,
                                            color1: Colors.blue,
                                            color2: Colors.red,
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

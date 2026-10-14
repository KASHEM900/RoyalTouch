import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/charts_utils.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class CryptoPriceTable extends StatefulWidget {
  final int idx;
  final CryptoCurrency crypto;
  const CryptoPriceTable({
    super.key,
    required this.idx,
    required this.crypto,
  });
  @override
  State<CryptoPriceTable> createState() => _CryptoPriceTableState();
}

class _CryptoPriceTableState extends State<CryptoPriceTable> {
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
                if (newPoint != points[points.length - 1].$2) {
                  rotatePoints(points, newPoint);
                }
              }
              double prev = points.isNotEmpty ? points[0].$2 : 0;
              var dataRows = <DataRow>[];
              for (final point in points) {
                dataRows.add(DataRow(
                  cells: <DataCell>[
                    DataCell(Text(
                        "${point.$1.hour.toString().padLeft(2, '0')}:${point.$1.minute.toString().padLeft(2, '0')}")),
                    DataCell(Text("\$${point.$2.toStringAsFixed(2)}")),
                    DataCell(RichText(
                      text: TextSpan(
                          text: (point.$2 - prev) > 0 ? '↑ ' : '↓ ',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: ((point.$2 - prev) > 0
                                  ? Colors.green
                                  : Colors.red)),
                          children: [
                            TextSpan(
                              text: (((point.$2 - prev) / prev) * 100)
                                  .abs()
                                  .toStringAsFixed(1),
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onBackground,
                                  fontWeight: FontWeight.normal),
                            ),
                            TextSpan(
                              text: "%",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onBackground,
                                  fontWeight: FontWeight.normal),
                            ),
                          ]),
                    )),
                  ],
                ));
                prev = point.$2;
              }
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 305,
                    width: MediaQuery.of(context).size.width,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: DataTable(
                        headingRowColor:
                            MaterialStateProperty.resolveWith<Color?>(
                                (Set<MaterialState> states) {
                          return Theme.of(context).colorScheme.secondary;
                        }),
                        dataRowColor: MaterialStateProperty.resolveWith<Color?>(
                            (Set<MaterialState> states) {
                          return Theme.of(context).colorScheme.secondary;
                        }),
                        columns: const <DataColumn>[
                          DataColumn(
                            label: Expanded(
                              child: Text(
                                'Time',
                                style: TextStyle(fontStyle: FontStyle.italic),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Text(
                                'Price',
                                style: TextStyle(fontStyle: FontStyle.italic),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Text(
                                'Change',
                                style: TextStyle(fontStyle: FontStyle.italic),
                              ),
                            ),
                          ),
                        ],
                        rows:
                            dataRows.reversed.toList().getRange(0, 3).toList(),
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

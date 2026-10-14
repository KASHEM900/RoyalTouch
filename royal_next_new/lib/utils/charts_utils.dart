import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/assets.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';

double getXAxisMax(List<(DateTime, double)> points) {
  return points.length.toDouble() - 1;
}

double getYAxisMax(List<(DateTime, double)> points) {
  double yMax = 0.0;
  for (int i = 0; i < points.length; i++) {
    if (points[i].$2 > yMax) {
      yMax = points[i].$2;
    }
  }
  return yMax;
}

double getYAxisMin(List<(DateTime, double)> points) {
  double yMin = double.maxFinite;
  for (int i = 0; i < points.length; i++) {
    if (points[i].$2 < yMin) {
      yMin = points[i].$2;
    }
  }
  return yMin;
}

List<(DateTime, double)> rotatePoints(
    List<(DateTime, double)> points, double? newPoint) {
  if (newPoint != null) {
    if (points.length > 3) points.removeAt(0);
    points.add((DateTime.now(), newPoint));
  }
  return points;
}

List<LineChartBarData> getCryptoBarData(
    CryptoCurrency crypto, int index, List<(DateTime, double)> points) {
  List<LineChartBarData> lineBarsData = [];
  lineBarsData.add(LineChartBarData(
    isCurved: true,
    color: Colors.transparent,
    barWidth: 6,
    isStrokeCapRound: true,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(
        show: true,
        color: calculateShade(crypto_color_map[crypto.code]!, 750)
            .withAlpha(179)), // 0.7 opacity equivalent
    spots: [
      for (int i = 0; i < points.length; i++)
        FlSpot((i).toDouble(), points[i].$2),
    ],
  ));
  return lineBarsData;
}

List<LineChartBarData> getStockBarData(
    Stock stock, int index, List<(DateTime, double)> points) {
  List<LineChartBarData> lineBarsData = [];
  lineBarsData.add(LineChartBarData(
    isCurved: true,
    color: calculateShade(stock_color_map[stock.code]!, 550),

    barWidth: 6,
    isStrokeCapRound: false,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(show: false),
    // shadow:
    //     Shadow(color: colorsList[index % colorsList.length], blurRadius: 10),
    spots: [
      for (int i = 0; i < points.length; i++)
        FlSpot((i).toDouble(), points[i].$2),
    ],
  ));
  return lineBarsData;
}

List<LineChartBarData> getAssetBarData(
    Asset asset, List<(DateTime, double)> points) {
  List<LineChartBarData> lineBarsData = [];
  lineBarsData.add(LineChartBarData(
    isCurved: true,
    color: calculateShade(
        asset.type == AssetType.Stock.name
            ? stock_color_map[asset.code]!
            : crypto_color_map[asset.code]!,
        550),
    barWidth: 6,
    isStrokeCapRound: true,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(
      show: true,
      color: calculateShade(
              asset.type == AssetType.Stock.name
                  ? stock_color_map[asset.code]!
                  : crypto_color_map[asset.code]!,
              750)
          .withAlpha(179), // 0.7 opacity equivalent
    ),
    spots: [
      for (int i = 0; i < points.length; i++)
        FlSpot((i).toDouble(), points[i].$2),
    ],
  ));
  return lineBarsData;
}

List<LineChartBarData> getWalletBarData(List<(DateTime, double)> points) {
  List<LineChartBarData> lineBarsData = [];
  lineBarsData.add(LineChartBarData(
    isCurved: true,
    color: calculateShade(AppColors.contentColorCyan, 550),
    barWidth: 5,
    isStrokeCapRound: true,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(
      show: true,
      color: calculateShade(AppColors.contentColorBlue, 550),
    ),
    spots: [
      for (int i = 0; i < points.length; i++)
        FlSpot((i).toDouble(), points[i].$2),
    ],
  ));
  return lineBarsData;
}

List<LineChartBarData> getStockMiniBarData(
    String code, List<(DateTime, double)> points) {
  List<LineChartBarData> lineBarsData = [];
  lineBarsData.add(LineChartBarData(
    isCurved: true,
    color: calculateShade(stock_color_map[code]!, 700),
    barWidth: 5,
    isStrokeCapRound: true,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(
      show: true,
      color: calculateShade(stock_color_map[code]!, 500),
    ),
    spots: [
      for (int i = 0; i < points.length; i++)
        FlSpot((i).toDouble(), points[i].$2),
    ],
  ));
  return lineBarsData;
}

List<LineChartBarData> getCryptoMiniBarData(
    String code, List<(DateTime, double)> points) {
  List<LineChartBarData> lineBarsData = [];
  lineBarsData.add(LineChartBarData(
    isCurved: true,
    color: calculateShade(crypto_color_map[code]!, 700),
    barWidth: 5,
    isStrokeCapRound: true,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(
      show: true,
      color: calculateShade(crypto_color_map[code]!, 500),
    ),
    spots: [
      for (int i = 0; i < points.length; i++)
        FlSpot((i).toDouble(), points[i].$2),
    ],
  ));
  return lineBarsData;
}

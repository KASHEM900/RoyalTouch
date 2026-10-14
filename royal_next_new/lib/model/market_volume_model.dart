// To parse this JSON data, do
//
//     final ipoDetailModel = ipoDetailModelFromJson(jsonString);

// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

List<MarketVolumeModel> volumeModelFromJson(String str) =>
    List<MarketVolumeModel>.from(
        json.decode(str).map((x) => MarketVolumeModel.fromJson(x)));

String indexModelToJson(List<MarketVolumeModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));


    MarketVolumeModel volumeInfoFromJson(String str) => MarketVolumeModel.fromJson(json.decode(str));

class MarketVolumeModel {
  MarketVolumeModel({
    required this.trD_SNO,
    required this.trD_TOTAL_TRADES,
    required this.trD_TOTAL_VOLUME,
    required this.trD_TOTAL_VALUE,
    required this.trD_LM_DATE_TIME,
  });

  String trD_SNO;
  String trD_TOTAL_TRADES;
  String trD_TOTAL_VOLUME;
  String trD_TOTAL_VALUE;
  String trD_LM_DATE_TIME;

  factory MarketVolumeModel.fromJson(Map<String, dynamic> json) =>
      MarketVolumeModel(
        trD_SNO: json["trD_SNO"].toString(),
        trD_TOTAL_TRADES: json["trD_TOTAL_TRADES"].toString(),
        trD_TOTAL_VOLUME: json["trD_TOTAL_VOLUME"].toString(),
        trD_TOTAL_VALUE: json["trD_TOTAL_VALUE"].toString(),
        trD_LM_DATE_TIME: json["trD_LM_DATE_TIME"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "trD_SNO": trD_SNO,
        "trD_TOTAL_TRADES": trD_TOTAL_TRADES,
        "trD_TOTAL_VOLUME": trD_TOTAL_VOLUME,
        "trD_TOTAL_VALUE": trD_TOTAL_VALUE,
        "trD_LM_DATE_TIME": trD_LM_DATE_TIME,
      };
}

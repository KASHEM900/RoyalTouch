// To parse this JSON data, do
//
//     final ipoDetailModel = ipoDetailModelFromJson(jsonString);

// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

List<ItemByCodeModel> itemsModelFromJson(String str) =>
    List<ItemByCodeModel>.from(json.decode(str).map((x) => ItemByCodeModel.fromJson(x)));

String itemsModelToJson(List<ItemByCodeModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ItemByCodeModel {
  ItemByCodeModel({
    required this.mkistaT_INSTRUMENT_CODE,
    required this.last_Trade_Price,
    required this.mkistaT_CLOSE_PRICE,
    required this.mkistaT_YDAY_CLOSE_PRICE,
    required this.deviation,
  });

  String mkistaT_INSTRUMENT_CODE;
  String last_Trade_Price;
  String mkistaT_CLOSE_PRICE;
  String mkistaT_YDAY_CLOSE_PRICE;
  String deviation;

  factory ItemByCodeModel.fromJson(Map<String, dynamic> json) => ItemByCodeModel(
        mkistaT_INSTRUMENT_CODE: json["mkistaT_INSTRUMENT_CODE"].toString(),
        // idX_DATE_TIME: json["idX_DATE_TIME"],
        last_Trade_Price: json["last_Trade_Price"].toString(),
        mkistaT_CLOSE_PRICE: json["mkistaT_CLOSE_PRICE"].toString(),
        mkistaT_YDAY_CLOSE_PRICE: json["mkistaT_YDAY_CLOSE_PRICE"].toString(),
        deviation: json["deviation"].toString(),
        //  tPrice: json["tPrice"],
      );

  Map<String, dynamic> toJson() => {
        "mkistaT_INSTRUMENT_CODE": mkistaT_INSTRUMENT_CODE,
        //  "idX_DATE_TIME": idX_DATE_TIME,
        "last_Trade_Price": last_Trade_Price,
        "mkistaT_CLOSE_PRICE": mkistaT_CLOSE_PRICE,
        "mkistaT_YDAY_CLOSE_PRICE": mkistaT_YDAY_CLOSE_PRICE,
        "deviation": deviation,
        //  "tPrice": tPrice,
      };
}

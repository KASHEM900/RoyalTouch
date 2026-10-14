// To parse this JSON data, do
//
//     final ipoListModel = ipoListModelFromJson(jsonString);

import 'dart:convert';

List<IpoListModel> ipoListModelFromJson(String str) => List<IpoListModel>.from(
    json.decode(str).map((x) => IpoListModel.fromJson(x)));

String ipoListModelToJson(List<IpoListModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class IpoListModel {
  IpoListModel({
    required this.sl,
    required this.ipoName,
  });

  String sl;
  String ipoName;

  factory IpoListModel.fromJson(Map<String, dynamic> json) => IpoListModel(
        sl: json["sl"],
        ipoName: json["ipoName"],
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "ipoName": ipoName,
      };
}

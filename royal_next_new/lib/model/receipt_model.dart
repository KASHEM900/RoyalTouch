// To parse this JSON data, do
//
//     final receiptModel = receiptModelFromJson(jsonString);

import 'dart:convert';

List<ReceiptModel> receiptModelFromJson(String str) => List<ReceiptModel>.from(
    json.decode(str).map((x) => ReceiptModel.fromJson(x)));

String receiptModelToJson(List<ReceiptModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ReceiptModel {
  ReceiptModel({
    required this.date,
    required this.voucherNo,
    required this.deposit,
    required this.withdraw,
  });

  String date;
  String voucherNo;
  String deposit;
  String withdraw;

  factory ReceiptModel.fromJson(Map<String, dynamic> json) => ReceiptModel(
        date: json["date"],
        voucherNo: json["voucherNo"],
        deposit: json["deposit"],
        withdraw: json["withdraw"],
      );

  Map<String, dynamic> toJson() => {
        "date": date,
        "voucherNo": voucherNo,
        "deposit": deposit,
        "withdraw": withdraw,
      };
}

// To parse this JSON data, do
//
//     final ledgerBalModel = ledgerBalModelFromJson(jsonString);

import 'dart:convert';

LedgerBalModel ledgerBalModelFromJson(String str) =>
    LedgerBalModel.fromJson(json.decode(str));

String ledgerBalModelToJson(LedgerBalModel data) => json.encode(data.toJson());

class LedgerBalModel {
  LedgerBalModel({
    required this.ledgerBalance,
  });

  double ledgerBalance;

  factory LedgerBalModel.fromJson(Map<String, dynamic> json) => LedgerBalModel(
        ledgerBalance: json["ledger_balance"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "ledger_balance": ledgerBalance,
      };
}

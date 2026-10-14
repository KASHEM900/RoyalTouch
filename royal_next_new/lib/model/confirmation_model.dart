// To parse this JSON data, do
//
//     final confirmationModel = confirmationModelFromJson(jsonString);

import 'dart:convert';

ConfirmationModel confirmationModelFromJson(String str) =>
    ConfirmationModel.fromJson(json.decode(str));

String confirmationModelToJson(ConfirmationModel data) =>
    json.encode(data.toJson());

class ConfirmationModel {
  ConfirmationModel({
    required this.ledgerBalBeforeTrading,
    required this.receipt,
    required this.payment,
    required this.netAmtOfTrading,
    required this.colsingBalOfDay,
    required this.confirmationMains,
  });

  String ledgerBalBeforeTrading;
  String receipt;
  String payment;
  String netAmtOfTrading;
  String colsingBalOfDay;
  List<ConfirmationMain> confirmationMains;

  factory ConfirmationModel.fromJson(Map<String, dynamic> json) =>
      ConfirmationModel(
        ledgerBalBeforeTrading: json["ledgerBalBeforeTrading"],
        receipt: json["receipt"],
        payment: json["payment"],
        netAmtOfTrading: json["netAmtOfTrading"],
        colsingBalOfDay: json["colsingBalOfDay"],
        confirmationMains: List<ConfirmationMain>.from(
            json["confirmationMains"].map((x) => ConfirmationMain.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "ledgerBalBeforeTrading": ledgerBalBeforeTrading,
        "receipt": receipt,
        "payment": payment,
        "netAmtOfTrading": netAmtOfTrading,
        "colsingBalOfDay": colsingBalOfDay,
        "confirmationMains":
            List<dynamic>.from(confirmationMains.map((x) => x.toJson())),
      };
}

class ConfirmationMain {
  ConfirmationMain({
    required this.exch,
    required this.code,
    required this.instrument,
    required this.buyQty,
    required this.buyRate,
    required this.buyAmt,
    required this.saleQty,
    required this.saleRate,
    required this.saleAmt,
    required this.balQty,
    required this.comBs,
    required this.balance,
    required this.naot,
  });

  String exch;
  String code;
  String instrument;
  String buyQty;
  String buyRate;
  String buyAmt;
  String saleQty;
  String saleRate;
  String saleAmt;
  String balQty;
  String comBs;
  String balance;
  String naot;

  factory ConfirmationMain.fromJson(Map<String, dynamic> json) =>
      ConfirmationMain(
        exch: json["exch"],
        code: json["code"],
        instrument: json["instrument"],
        buyQty: json["buyQty"],
        buyRate: json["buyRate"],
        buyAmt: json["buyAmt"],
        saleQty: json["saleQty"],
        saleRate: json["saleRate"],
        saleAmt: json["saleAmt"],
        balQty: json["balQty"],
        comBs: json["comBS"],
        balance: json["balance"],
        naot: json["naot"],
      );

  Map<String, dynamic> toJson() => {
        "exch": exch,
        "code": code,
        "instrument": instrument,
        "buyQty": buyQty,
        "buyRate": buyRate,
        "buyAmt": buyAmt,
        "saleQty": saleQty,
        "saleRate": saleRate,
        "saleAmt": saleAmt,
        "balQty": balQty,
        "comBS": comBs,
        "balance": balance,
        "naot": naot,
      };
}

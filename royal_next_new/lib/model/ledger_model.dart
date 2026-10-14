// To parse this JSON data, do
//
//     final ledgerModel = ledgerModelFromJson(jsonString);

import 'dart:convert';

LedgerModel ledgerModelFromJson(String str) =>
    LedgerModel.fromJson(json.decode(str));

String ledgerModelToJson(LedgerModel data) => json.encode(data.toJson());

class LedgerModel {
  LedgerModel({
    required this.accHolderName,
    required this.fathersName,
    required this.mothersName,
    required this.accNo,
    required this.boId,
    required this.address,
    required this.ledgerMains,
  });

  String accHolderName;
  String fathersName;
  String mothersName;
  String accNo;
  String boId;
  String address;
  List<LedgerMain> ledgerMains;

  factory LedgerModel.fromJson(Map<String, dynamic> json) => LedgerModel(
        accHolderName: json["accHolderName"],
        fathersName: json["fathersName"],
        mothersName: json["mothersName"],
        accNo: json["accNo"],
        boId: json["boId"],
        address: json["address"],
        ledgerMains: List<LedgerMain>.from(
            json["ledgerMains"].map((x) => LedgerMain.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "accHolderName": accHolderName,
        "fathersName": fathersName,
        "mothersName": mothersName,
        "accNo": accNo,
        "boId": boId,
        "address": address,
        "ledgerMains": List<dynamic>.from(ledgerMains.map((x) => x.toJson())),
      };
}

class LedgerMain {
  LedgerMain({
    required this.date,
    required this.type,
    required this.instrument,
    required this.quantity,
    required this.rate,
    required this.debit,
    required this.credit,
    required this.commission,
    required this.balance,
  });

  String date;
  String type;
  String instrument;
  String quantity;
  String rate;
  String debit;
  String credit;
  String commission;
  String balance;

  factory LedgerMain.fromJson(Map<String, dynamic> json) => LedgerMain(
        date: json["date"],
        type: json["type"],
        instrument: json["instrument"],
        quantity: json["quantity"],
        rate: json["rate"],
        debit: json["debit"],
        credit: json["credit"],
        commission: json["commission"],
        balance: json["balance"],
      );

  Map<String, dynamic> toJson() => {
        "date": date,
        "type": type,
        "instrument": instrument,
        "quantity": quantity,
        "rate": rate,
        "debit": debit,
        "credit": credit,
        "commission": commission,
        "balance": balance,
      };
}

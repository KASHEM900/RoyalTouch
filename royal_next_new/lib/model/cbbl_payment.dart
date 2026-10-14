// To parse this JSON data, do
//
//     final welcome = welcomeFromJson(jsonString);

import 'dart:convert';

List<CdblPayment> cdblPaymentFromJson(String str) => List<CdblPayment>.from(
    json.decode(str).map((x) => CdblPayment.fromJson(x)));

String cdblPaymentToJson(List<CdblPayment> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CdblPayment {
  CdblPayment({
    required this.year,
    required this.duration,
    required this.amount,
    required this.date,
    required this.note,
  });

  String year;
  String duration;
  String amount;
  String date;
  String note;

  factory CdblPayment.fromJson(Map<String, dynamic> json) => CdblPayment(
        year: json["year"],
        duration: json["duration"],
        amount: json["amount"],
        date: json["date"],
        note: json["note"],
      );

  Map<String, dynamic> toJson() => {
        "year": year,
        "duration": duration,
        "amount": amount,
        "date": date,
        "note": note,
      };
}

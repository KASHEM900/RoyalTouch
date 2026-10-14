// To parse this JSON data, do
//
//     final BOAccHolder = BORegistrationFromJson(jsonString);

import 'dart:convert';

List<BOAccHolder> BORegistrationFromJson(String str) => List<BOAccHolder>.from(
    json.decode(str).map((x) => BOAccHolder.fromJson(x)));

String BORegistrationToJson(List<BOAccHolder> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BOAccHolder {
  BOAccHolder({
    required this.TRACKINGNO,
    required this.fFirstName,
    required this.fLastName,
    required this.fDoB,
    required this.fSex,
    required this.fFName,
    required this.fMName,
    required this.fSpouseName,
    required this.fOccupation,
    required this.fNID,
  });

  String TRACKINGNO;
  String fFirstName;
  String fLastName;
  String fDoB;
  String fSex;
  String fFName;
  String fMName;
  String fSpouseName;
  String fOccupation;
  String fNID;

  factory BOAccHolder.fromJson(Map<String, dynamic> json) => BOAccHolder(
        TRACKINGNO: json["TRACKINGNO"],
        fFirstName: json["fFirstName"],
        fLastName: json["fLastName"],
        fDoB: json["fDoB"],
        fSex: json["fSex"],
        fFName: json["fFName"],
        fMName: json["fMName"],
        fSpouseName: json["fSpouseName"],
        fOccupation: json["fOccupation"],
        fNID: json["fNID"],
      );

  Map<String, dynamic> toJson() => {
        "TRACKINGNO": TRACKINGNO,
        "fFirstName": fFirstName,
        "fLastName": fLastName,
        "fDoB": fDoB,
        "fSex": fSex,
        "fFName": fFName,
        "fMName": fMName,
        "fSpouseName": fSpouseName,
        "fOccupation": fOccupation,
        "fNID": fNID,
      };
}

// For RemoteService and controller, use BOAccHolder as the model class
// Example usage:
// RemoteService.submitAccountHolderInfo(BOAccHolder data)

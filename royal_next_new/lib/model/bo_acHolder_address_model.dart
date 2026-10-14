import 'dart:convert';

List<BOAccHolderAddress> BORegistrationFromJson(String str) =>
    List<BOAccHolderAddress>.from(
        json.decode(str).map((x) => BOAccHolderAddress.fromJson(x)));

String BORegistrationToJson(List<BOAccHolderAddress> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BOAccHolderAddress {
  BOAccHolderAddress({
    required this.TRACKINGNO,
    required this.fAddress,
    required this.fCity,
    required this.fPostCode,
    required this.fDivision,
    required this.fCountry,
  });

  String TRACKINGNO;
  String fAddress;
  String fCity;
  String fPostCode;
  String fDivision;
  String fCountry;

  factory BOAccHolderAddress.fromJson(Map<String, dynamic> json) =>
      BOAccHolderAddress(
        TRACKINGNO: json["TRACKINGNO"],
        fAddress: json["fAddress"],
        fCity: json["fCity"],
        fPostCode: json["fPostCode"],
        fDivision: json["fDivision"],
        fCountry: json["fCountry"],
      );

  Map<String, dynamic> toJson() => {
        "TRACKINGNO": TRACKINGNO,
        "fAddress": fAddress,
        "fCity": fCity,
        "fPostCode": fPostCode,
        "fDivision": fDivision,
        "fCountry": fCountry,
      };
}

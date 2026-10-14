import 'dart:convert';

List<BOAcHolderBankModel> BORegistrationFromJson(String str) =>
    List<BOAcHolderBankModel>.from(
        json.decode(str).map((x) => BOAcHolderBankModel.fromJson(x)));

String BORegistrationToJson(List<BOAcHolderBankModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BOAcHolderBankModel {
  final String TRACKINGNO;
  final String BANKNAME;
  final String BANKDISTRICT;
  final String BANKBRANCH;
  final String BANKROUTING;
  final String BANKAC;
  final String fTIN;

  BOAcHolderBankModel({
    required this.TRACKINGNO,
    required this.BANKNAME,
    required this.BANKDISTRICT,
    required this.BANKBRANCH,
    required this.BANKROUTING,
    required this.BANKAC,
    required this.fTIN,
  });

  factory BOAcHolderBankModel.fromJson(Map<String, dynamic> json) =>
      BOAcHolderBankModel(
        TRACKINGNO: json["TRACKINGNO"],
        BANKNAME: json["BANKNAME"],
        BANKDISTRICT: json["BANKDISTRICT"],
        BANKBRANCH: json["BANKBRANCH"],
        BANKROUTING: json["BANKROUTING"],
        BANKAC: json["BANKAC"],
        fTIN: json["fTIN"],
      );

  Map<String, dynamic> toJson() => {
        'TRACKINGNO': TRACKINGNO,
        'BANKNAME': BANKNAME,
        'BANKDISTRICT': BANKDISTRICT,
        'BANKBRANCH': BANKBRANCH,
        'BANKROUTING': BANKROUTING,
        'BANKAC': BANKAC,
        'fTIN': fTIN,
      };
}

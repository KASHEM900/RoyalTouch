import 'dart:convert';

List<BOAccBranchACT> BORegistrationFromJson(String str) =>
    List<BOAccBranchACT>.from(
        json.decode(str).map((x) => BOAccBranchACT.fromJson(x)));

String BORegistrationToJson(List<BOAccBranchACT> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BOAccBranchACT {
  BOAccBranchACT({
    required this.TRACKINGNO,
    required this.ToC,
    required this.DesireBranch,
    this.RefarralCode = '',
  });

  String TRACKINGNO;
  String ToC;
  String DesireBranch;
  String RefarralCode;

  factory BOAccBranchACT.fromJson(Map<String, dynamic> json) => BOAccBranchACT(
        TRACKINGNO: json["TRACKINGNO"],
        ToC: json["ToC"],
        DesireBranch: json["DesireBranch"],
        RefarralCode: json["RefarralCode"],
      );

  Map<String, dynamic> toJson() => {
        "TRACKINGNO": TRACKINGNO,
        "ToC": ToC,
        "DesireBranch": DesireBranch,
        "RefarralCode": RefarralCode,
      };
}

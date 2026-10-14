// To parse this JSON data, do
//
//     final userCodes = userCodesFromJson(jsonString);

import 'dart:convert';

List<UserCodes> userCodesFromJson(String str) {
  try {
    final decoded = json.decode(str);
    if (decoded is List) {
      return List<UserCodes>.from(decoded.map((x) => UserCodes.fromJson(x)));
    }
  } catch (e) {
    print('[userCodesFromJson] parse error: $e');
  }
  return <UserCodes>[];
}

String userCodesToJson(List<UserCodes> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UserCodes {
  UserCodes({
    required this.sl,
    required this.rCode,
    required this.name,
    required this.amount,
    required this.ledgerBal,
    required this.matureBal,
  });

  String sl;
  String rCode;
  String name;
  String amount;
  String ledgerBal;
  String matureBal;

  factory UserCodes.fromJson(Map<String, dynamic> json) => UserCodes(
        sl: json["sl"] != null ? json["sl"].toString() : '',
        rCode: json["rCode"] != null ? json["rCode"].toString() : '',
        name: json["name"] != null ? json["name"].toString() : '',
        amount: json["amount"] != null ? json["amount"].toString() : '',
        ledgerBal:
            json["ledgerBal"] != null ? json["ledgerBal"].toString() : '',
        matureBal:
            json["matureBal"] != null ? json["matureBal"].toString() : '',
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "rCode": rCode,
        "name": name,
        "amount": amount,
        "ledgerBal": ledgerBal,
        "matureBal": matureBal,
      };
}

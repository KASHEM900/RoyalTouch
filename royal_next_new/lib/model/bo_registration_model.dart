// To parse this JSON data, do
//
//     final BORegistration = BORegistrationFromJson(jsonString);

import 'dart:convert';

List<BORegistration> BORegistrationFromJson(String str) =>
    List<BORegistration>.from(
        json.decode(str).map((x) => BORegistration.fromJson(x)));

String BORegistrationToJson(List<BORegistration> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BORegistration {
  BORegistration({
    required this.TrackingNo,
    required this.FirstName,
    required this.LastName,
    required this.Email,
    required this.Mobile,
    required this.Password,
    required this.PromoCode,
  });

  String TrackingNo;
  String FirstName;
  String LastName;
  String Email;
  String Mobile;
  String Password;
  String PromoCode;

  factory BORegistration.fromJson(Map<String, dynamic> json) => BORegistration(
        TrackingNo: json["TrackingNo"],
        FirstName: json["FirstName"],
        LastName: json["LastName"],
        Email: json["Email"],
        Mobile: json["Mobile"],
        Password: json["Password"],
        PromoCode: json["PromoCode"],
      );

  Map<String, dynamic> toJson() => {
        "TrackingNo": TrackingNo,
        "FirstName": FirstName,
        "LastName": LastName,
        "Email": Email,
        "Mobile": Mobile,
        "Password": Password,
        "PromoCode": PromoCode
      };
}

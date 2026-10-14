// To parse this JSON data, do
//
//     final welcome = welcomeFromJson(jsonString);

import 'dart:convert';

CdblInfo cdblInfoFromJson(String str) => CdblInfo.fromJson(json.decode(str));

String cdblInfoToJson(CdblInfo data) => json.encode(data.toJson());

class CdblInfo {
  CdblInfo({
    required this.boId,
    required this.boType,
    required this.boCategory,
    required this.firstHolderName,
    required this.secondHolderName,
    required this.thirdHolderName,
    required this.contactPerson,
    required this.sex,
    required this.dob,
    required this.regNo,
    required this.fatherName,
    required this.motherName,
    required this.occupation,
    required this.residency,
    required this.country,
    required this.address,
    required this.city,
    required this.division,
    required this.postalCode,
    required this.mobile,
    required this.fax,
    required this.email,
    required this.statementCycleCode,
    required this.nationality,
    required this.comRegDate,
    required this.bank,
    required this.bankBranch,
    required this.bankAc,
    required this.routing,
    required this.electronicDivident,
    required this.passportNo,
    required this.passportIssueDate,
    required this.passportExpiryDate,
    required this.passportIssuePlace,
    required this.taxExemption,
    required this.taxIdentficationNo,
    required this.exchangeName,
    required this.tradingId,
    required this.aCode,
    required this.oDate,
  });

  String boId;
  String boType;
  String boCategory;
  String firstHolderName;
  String secondHolderName;
  String thirdHolderName;
  String contactPerson;
  String sex;
  String dob;
  String regNo;
  String fatherName;
  String motherName;
  String occupation;
  String residency;
  String country;
  String address;
  String city;
  String division;
  String postalCode;
  String mobile;
  String fax;
  String email;
  String statementCycleCode;
  String nationality;
  String comRegDate;
  String bank;
  String bankBranch;
  String bankAc;
  String routing;
  String electronicDivident;
  String passportNo;
  String passportIssueDate;
  String passportExpiryDate;
  String passportIssuePlace;
  String taxExemption;
  String taxIdentficationNo;
  String exchangeName;
  String tradingId;
  String aCode;
  String oDate;

  factory CdblInfo.fromJson(Map<String, dynamic> json) => CdblInfo(
        boId: json["boId"],
        boType: json["boType"],
        boCategory: json["boCategory"],
        firstHolderName: json["firstHolderName"],
        secondHolderName: json["secondHolderName"],
        thirdHolderName: json["thirdHolderName"],
        contactPerson: json["contactPerson"],
        sex: json["sex"],
        dob: json["dob"],
        regNo: json["regNo"],
        fatherName: json["fatherName"],
        motherName: json["motherName"],
        occupation: json["occupation"],
        residency: json["residency"],
        country: json["country"],
        address: json["address"],
        city: json["city"],
        division: json["division"],
        postalCode: json["postalCode"],
        mobile: json["mobile"],
        fax: json["fax"],
        email: json["email"],
        statementCycleCode: json["statementCycleCode"],
        nationality: json["nationality"],
        comRegDate: json["comRegDate"],
        bank: json["bank"],
        bankBranch: json["bankBranch"],
        bankAc: json["bankAc"],
        routing: json["routing"],
        electronicDivident: json["electronicDivident"],
        passportNo: json["passportNo"],
        passportIssueDate: json["passportIssueDate"],
        passportExpiryDate: json["passportExpiryDate"],
        passportIssuePlace: json["passportIssuePlace"],
        taxExemption: json["taxExemption"],
        taxIdentficationNo: json["taxIdentficationNo"],
        exchangeName: json["exchangeName"],
        tradingId: json["tradingID"],
        aCode: json["aCode"],
        oDate: json["oDate"],
      );

  Map<String, dynamic> toJson() => {
        "boId": boId,
        "boType": boType,
        "boCategory": boCategory,
        "firstHolderName": firstHolderName,
        "secondHolderName": secondHolderName,
        "thirdHolderName": thirdHolderName,
        "contactPerson": contactPerson,
        "sex": sex,
        "dob": dob,
        "regNo": regNo,
        "fatherName": fatherName,
        "motherName": motherName,
        "occupation": occupation,
        "residency": residency,
        "country": country,
        "address": address,
        "city": city,
        "division": division,
        "postalCode": postalCode,
        "mobile": mobile,
        "fax": fax,
        "email": email,
        "statementCycleCode": statementCycleCode,
        "nationality": nationality,
        "comRegDate": comRegDate,
        "bank": bank,
        "bankBranch": bankBranch,
        "bankAc": bankAc,
        "routing": routing,
        "electronicDivident": electronicDivident,
        "passportNo": passportNo,
        "passportIssueDate": passportIssueDate,
        "passportExpiryDate": passportExpiryDate,
        "passportIssuePlace": passportIssuePlace,
        "taxExemption": taxExemption,
        "taxIdentficationNo": taxIdentficationNo,
        "exchangeName": exchangeName,
        "tradingID": tradingId,
        "aCode": aCode,
        "oDate": oDate,
      };
}

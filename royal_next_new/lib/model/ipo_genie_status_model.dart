// To parse this JSON data, do
//
//     final genieStatusModel = genieStatusModelFromJson(jsonString);

import 'dart:convert';

GenieStatusModel genieStatusModelFromJson(String str) => GenieStatusModel.fromJson(json.decode(str));

String genieStatusModelToJson(GenieStatusModel data) => json.encode(data.toJson());

class GenieStatusModel {
  GenieStatusModel({
    required this.activeStatus,
  });

  bool activeStatus;

  factory GenieStatusModel.fromJson(Map<String, dynamic> json) => GenieStatusModel(
    activeStatus: json["active_status"],
  );

  Map<String, dynamic> toJson() => {
    "active_status": activeStatus,
  };
}

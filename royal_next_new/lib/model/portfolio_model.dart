// To parse this JSON data, do
//
//     final portfolioModel = portfolioModelFromJson(jsonString);

import 'dart:convert';

PortfolioModel portfolioModelFromJson(String str) =>
    PortfolioModel.fromJson(json.decode(str));

String portfolioModelToJson(PortfolioModel data) => json.encode(data.toJson());

class PortfolioModel {
  PortfolioModel({
    required this.accHolderName,
    required this.fathersName,
    required this.mothersName,
    required this.accNo,
    required this.boId,
    required this.address,
    required this.portfolioMains,
    required this.portfolioPendingIpoApps,
    required this.totalBuyCost,
    required this.marketValue,
    required this.maturedBalance,
    required this.equity,
    required this.saleReceivable,
    required this.ledgerBalance,
    required this.realisedGainLoss,
    required this.accredCharges,
    required this.unRealisedCapitalGainLoss,
    required this.chargesAndFees,
    required this.totalCapitalGainLoss,
    required this.marginableSubTotal,
    required this.nonMarginableSubTotal,
    required this.grandSubTotal,
  });

  String? accHolderName;
  String? fathersName;
  String? mothersName;
  String? accNo;
  String? boId;
  String? address;
  List<PortfolioMain> portfolioMains;
  List<PortfolioPendingIpoApp> portfolioPendingIpoApps;
  String? totalBuyCost;
  String? marketValue;
  String? maturedBalance;
  String? equity;
  dynamic saleReceivable;
  String? ledgerBalance;
  dynamic realisedGainLoss;
  String? accredCharges;
  String? unRealisedCapitalGainLoss;
  String? chargesAndFees;
  String? totalCapitalGainLoss;
  SubTotal marginableSubTotal;
  SubTotal nonMarginableSubTotal;
  SubTotal grandSubTotal;

  factory PortfolioModel.fromJson(Map<String, dynamic> json) => PortfolioModel(
        accHolderName: json["accHolderName"] ?? " ",
        fathersName: json["fathersName"] ?? " ",
        mothersName: json["mothersName"],
        accNo: json["accNo"] ?? " ",
        boId: json["boId"] ?? " ",
        address: json["address"] ?? " ",
        portfolioMains: List<PortfolioMain>.from(
            json["portfolioMains"].map((x) => PortfolioMain.fromJson(x))),
        portfolioPendingIpoApps: List<PortfolioPendingIpoApp>.from(
            json["portfolioPendingIPOApps"]
                .map((x) => PortfolioPendingIpoApp.fromJson(x))),
        totalBuyCost: json["totalBuyCost"] ?? " ",
        marketValue: json["marketValue"] ?? " ",
        maturedBalance: json["maturedBalance"] ?? " ",
        equity: json["equity"] ?? " ",
        saleReceivable: json["saleReceivable"] ?? " ",
        ledgerBalance: json["ledgerBalance"] ?? " ",
        realisedGainLoss: json["realisedGainLoss"] ?? " ",
        accredCharges: json["accredCharges"] ?? "" ?? " ",
        unRealisedCapitalGainLoss: json["unRealisedCapitalGainLoss"] ?? " ",
        chargesAndFees: json["chargesAndFees"] ?? " ",
        totalCapitalGainLoss: json["totalCapitalGainLoss"] ?? " ",
        marginableSubTotal: SubTotal.fromJson(json["marginableSubTotal"]),
        nonMarginableSubTotal: SubTotal.fromJson(json["nonMarginableSubTotal"]),
        grandSubTotal: SubTotal.fromJson(json["grandSubTotal"]),
      );

  Map<String, dynamic> toJson() => {
        "accHolderName": accHolderName,
        "fathersName": fathersName,
        "mothersName": mothersName,
        "accNo": accNo,
        "boId": boId,
        "address": address,
        "portfolioMains":
            List<dynamic>.from(portfolioMains.map((x) => x.toJson())),
        "portfolioPendingIPOApps":
            List<dynamic>.from(portfolioPendingIpoApps.map((x) => x.toJson())),
        "totalBuyCost": totalBuyCost,
        "marketValue": marketValue,
        "maturedBalance": maturedBalance,
        "equity": equity,
        "saleReceivable": saleReceivable,
        "ledgerBalance": ledgerBalance,
        "realisedGainLoss": realisedGainLoss,
        "accredCharges": accredCharges,
        "unRealisedCapitalGainLoss": unRealisedCapitalGainLoss,
        "chargesAndFees": chargesAndFees,
        "totalCapitalGainLoss": totalCapitalGainLoss,
        "marginableSubTotal": marginableSubTotal.toJson(),
        "nonMarginableSubTotal": nonMarginableSubTotal.toJson(),
        "grandSubTotal": grandSubTotal.toJson(),
      };
}

class SubTotal {
  SubTotal({
    required this.subTotalCost,
    required this.subMarketValue,
    required this.subRealisedGainLoss,
  });

  double subTotalCost;
  double subMarketValue;
  double subRealisedGainLoss;

  factory SubTotal.fromJson(Map<String, dynamic> json) => SubTotal(
        subTotalCost: json["subTotalCost"].toDouble() ?? " ",
        subMarketValue: json["subMarketValue"].toDouble() ?? " ",
        subRealisedGainLoss: json["subRealisedGainLoss"].toDouble() ?? " ",
      );

  Map<String, dynamic> toJson() => {
        "subTotalCost": subTotalCost,
        "subMarketValue": subMarketValue,
        "subRealisedGainLoss": subRealisedGainLoss,
      };
}

class PortfolioMain {
  PortfolioMain({
    required this.sl,
    required this.instrument,
    required this.total,
    required this.free,
    required this.lock,
    required this.avgPrice,
    required this.totalCost,
    required this.marketRate,
    required this.marketValue,
    required this.gainLoss,
    required this.percentage,
    required this.margin,
  });

  String sl;
  String instrument;
  String total;
  String free;
  String lock;
  String avgPrice;
  String totalCost;
  String marketRate;
  String marketValue;
  String gainLoss;
  String percentage;
  String margin;

  factory PortfolioMain.fromJson(Map<String, dynamic> json) => PortfolioMain(
        sl: json["sl"] ?? "",
        instrument: json["instrument"] ?? "",
        total: json["total"] ?? "",
        free: json["free"] ?? "",
        lock: json["lock"] ?? "",
        avgPrice: json["avgPrice"] ?? "",
        totalCost: json["totalCost"] ?? "",
        marketRate: json["marketRate"] ?? "",
        marketValue: json["marketValue"] ?? "",
        gainLoss: json["gainLoss"] ?? "",
        percentage: json["percentage"] ?? "",
        margin: json["margin"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "instrument": instrument,
        "total": total,
        "free": free,
        "lock": lock,
        "avgPrice": avgPrice,
        "totalCost": totalCost,
        "marketRate": marketRate,
        "marketValue": marketValue,
        "gainLoss": gainLoss,
        "percentage": percentage,
        "margin": margin,
      };
}

class PortfolioPendingIpoApp {
  PortfolioPendingIpoApp({
    required this.sl,
    required this.ipoName,
    required this.ipoAmount,
    required this.appliedDate,
  });

  String sl;
  String ipoName;
  String ipoAmount;
  String appliedDate;

  factory PortfolioPendingIpoApp.fromJson(Map<String, dynamic> json) =>
      PortfolioPendingIpoApp(
        sl: json["sl"],
        ipoName: json["ipoName"],
        ipoAmount: json["ipoAmount"],
        appliedDate: json["appliedDate"],
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "ipoName": ipoName,
        "ipoAmount": ipoAmount,
        "appliedDate": appliedDate,
      };
}

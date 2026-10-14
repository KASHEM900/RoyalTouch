// To parse this JSON data, do
//
//     final portfolioLiveModel = portfolioLiveModelFromJson(jsonString);

import 'dart:convert';

PortfolioLiveModel portfolioLiveModelFromJson(String str) =>
    PortfolioLiveModel.fromJson(json.decode(str));

String portfolioLiveModelToJson(PortfolioLiveModel data) =>
    json.encode(data.toJson());

class PortfolioLiveModel {
  PortfolioLiveModel({
    required this.portfolioMains,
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

  List<PortfolioMain> portfolioMains;
  dynamic totalBuyCost;
  dynamic marketValue;
  dynamic maturedBalance;
  dynamic equity;
  dynamic saleReceivable;
  dynamic ledgerBalance;
  dynamic realisedGainLoss;
  dynamic accredCharges;
  dynamic unRealisedCapitalGainLoss;
  dynamic chargesAndFees;
  dynamic totalCapitalGainLoss;
  SubTotalLive marginableSubTotal;
  SubTotalLive nonMarginableSubTotal;
  SubTotalLive grandSubTotal;

  factory PortfolioLiveModel.fromJson(Map<String, dynamic> json) =>
      PortfolioLiveModel(
        portfolioMains: List<PortfolioMain>.from(
            json["portfolioMains"].map((x) => PortfolioMain.fromJson(x))),
        totalBuyCost: json["totalBuyCost"],
        marketValue: json["marketValue"],
        maturedBalance: json["maturedBalance"],
        equity: json["equity"],
        saleReceivable: json["saleReceivable"],
        ledgerBalance: json["ledgerBalance"],
        realisedGainLoss: json["realisedGainLoss"],
        accredCharges: json["accredCharges"],
        unRealisedCapitalGainLoss: json["unRealisedCapitalGainLoss"],
        chargesAndFees: json["chargesAndFees"],
        totalCapitalGainLoss: json["totalCapitalGainLoss"],
        marginableSubTotal: SubTotalLive.fromJson(json["marginableSubTotal"]),
        nonMarginableSubTotal:
            SubTotalLive.fromJson(json["nonMarginableSubTotal"]),
        grandSubTotal: SubTotalLive.fromJson(json["grandSubTotal"]),
      );

  Map<String, dynamic> toJson() => {
        "portfolioMains":
            List<dynamic>.from(portfolioMains.map((x) => x.toJson())),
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

class SubTotalLive {
  SubTotalLive({
    required this.subTotalCost,
    required this.subMarketValue,
    required this.subRealisedGainLoss,
  });

  double subTotalCost;
  double subMarketValue;
  double subRealisedGainLoss;

  factory SubTotalLive.fromJson(Map<String, dynamic> json) => SubTotalLive(
        subTotalCost: json["subTotalCost"].toDouble(),
        subMarketValue: json["subMarketValue"].toDouble(),
        subRealisedGainLoss: json["subRealisedGainLoss"].toDouble(),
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
        sl: json["sl"],
        instrument: json["instrument"],
        total: json["total"],
        free: json["free"],
        lock: json["lock"],
        avgPrice: json["avgPrice"],
        totalCost: json["totalCost"],
        marketRate: json["marketRate"],
        marketValue: json["marketValue"],
        gainLoss: json["gainLoss"],
        percentage: json["percentage"],
        margin: json["margin"],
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

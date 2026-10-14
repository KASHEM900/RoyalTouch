// To parse this JSON data, do
//
//     final detailModel = detailModelFromJson(jsonString);

import 'dart:convert';

DetailModel detailModelFromJson(String str) =>
    DetailModel.fromJson(json.decode(str));

String detailModelToJson(DetailModel data) => json.encode(data.toJson());

class DetailModel {
  DetailModel({
    required this.accHolderName,
    required this.fathersName,
    required this.mothersName,
    required this.accNo,
    required this.boId,
    required this.address,
    required this.jointHolder,
    required this.openingShareBal,
    required this.ledgerBal,
    required this.portfolioValueMarketPrice,
    required this.portfolioValueCostPric,
    required this.deposit,
    required this.withdrawnAmount,
    required this.charges,
    required this.netDeposit,
    required this.realisedCapitalGainLoss,
    required this.portfolioDetailsMains,
    required this.portfolioDetailsIpo,
    required this.portfolioDetailsBonus,
    required this.portfolioDetailsRight,
  });

  String accHolderName;
  String fathersName;
  String mothersName;
  String accNo;
  String boId;
  String address;
  String jointHolder;
  String openingShareBal;
  String ledgerBal;
  String portfolioValueMarketPrice;
  String portfolioValueCostPric;
  String deposit;
  String withdrawnAmount;
  String charges;
  String netDeposit;
  String realisedCapitalGainLoss;
  List<PortfolioDetailsMain> portfolioDetailsMains;
  List<PortfolioDetailsIpo> portfolioDetailsIpo;
  List<PortfolioDetailsBonus> portfolioDetailsBonus;
  List<PortfolioDetailsRight> portfolioDetailsRight;

  factory DetailModel.fromJson(Map<String, dynamic> json) => DetailModel(
        accHolderName: json["accHolderName"],
        fathersName: json["fathersName"],
        mothersName: json["mothersName"],
        accNo: json["accNo"],
        boId: json["boId"],
        address: json["address"],
        jointHolder: json["jointHolder"],
        openingShareBal: json["openingShareBal"],
        ledgerBal: json["ledgerBal"],
        portfolioValueMarketPrice: json["portfolioValueMarketPrice"],
        portfolioValueCostPric: json["portfolioValueCostPric"],
        deposit: json["deposit"],
        withdrawnAmount: json["withdrawnAmount"],
        charges: json["charges"],
        netDeposit: json["netDeposit"],
        realisedCapitalGainLoss: json["realisedCapitalGainLoss"],
        portfolioDetailsMains: List<PortfolioDetailsMain>.from(
            json["portfolioDetailsMains"]
                .map((x) => PortfolioDetailsMain.fromJson(x))),
        portfolioDetailsIpo: List<PortfolioDetailsIpo>.from(
            json["portfolioDetailsIPO"]
                .map((x) => PortfolioDetailsIpo.fromJson(x))),
        portfolioDetailsBonus: List<PortfolioDetailsBonus>.from(
            json["portfolioDetailsBonus"]
                .map((x) => PortfolioDetailsBonus.fromJson(x))),
        portfolioDetailsRight: List<PortfolioDetailsRight>.from(
            json["portfolioDetailsRight"]
                .map((x) => PortfolioDetailsRight.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "accHolderName": accHolderName,
        "fathersName": fathersName,
        "mothersName": mothersName,
        "accNo": accNo,
        "boId": boId,
        "address": address,
        "jointHolder": jointHolder,
        "openingShareBal": openingShareBal,
        "ledgerBal": ledgerBal,
        "portfolioValueMarketPrice": portfolioValueMarketPrice,
        "portfolioValueCostPric": portfolioValueCostPric,
        "deposit": deposit,
        "withdrawnAmount": withdrawnAmount,
        "charges": charges,
        "netDeposit": netDeposit,
        "realisedCapitalGainLoss": realisedCapitalGainLoss,
        "portfolioDetailsMains":
            List<dynamic>.from(portfolioDetailsMains.map((x) => x.toJson())),
        "portfolioDetailsIPO":
            List<dynamic>.from(portfolioDetailsIpo.map((x) => x.toJson())),
        "portfolioDetailsBonus":
            List<dynamic>.from(portfolioDetailsBonus.map((x) => x.toJson())),
        "portfolioDetailsRight":
            List<dynamic>.from(portfolioDetailsRight.map((x) => x.toJson())),
      };
}

class PortfolioDetailsIpo {
  PortfolioDetailsIpo({
    required this.sl,
    required this.instrument,
    required this.quantit,
    required this.amount,
    required this.date,
  });

  String sl;
  String instrument;
  String quantit;
  String amount;
  String date;

  factory PortfolioDetailsIpo.fromJson(Map<String, dynamic> json) =>
      PortfolioDetailsIpo(
        sl: json["sl"],
        instrument: json["instrument"],
        quantit: json["quantit"],
        amount: json["amount"],
        date: json["date"],
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "instrument": instrument,
        "quantit": quantit,
        "amount": amount,
        "date": date,
      };
}

class PortfolioDetailsBonus {
  PortfolioDetailsBonus({
    required this.sl,
    required this.instrument,
    required this.quantit,
    required this.amount,
    required this.date,
  });

  String sl;
  String instrument;
  String quantit;
  String amount;
  String date;

  factory PortfolioDetailsBonus.fromJson(Map<String, dynamic> json) =>
      PortfolioDetailsBonus(
        sl: json["sl"],
        instrument: json["instrument"],
        quantit: json["quantit"],
        amount: json["amount"],
        date: json["date"],
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "instrument": instrument,
        "quantit": quantit,
        "amount": amount,
        "date": date,
      };
}

class PortfolioDetailsRight {
  PortfolioDetailsRight({
    required this.sl,
    required this.instrument,
    required this.quantit,
    required this.amount,
    required this.date,
  });

  String sl;
  String instrument;
  String quantit;
  String amount;
  String date;

  factory PortfolioDetailsRight.fromJson(Map<String, dynamic> json) =>
      PortfolioDetailsRight(
        sl: json["sl"],
        instrument: json["instrument"],
        quantit: json["quantit"],
        amount: json["amount"],
        date: json["date"],
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "instrument": instrument,
        "quantit": quantit,
        "amount": amount,
        "date": date,
      };
}

class PortfolioDetailsMain {
  PortfolioDetailsMain({
    required this.sl,
    required this.instrument,
    required this.boughtQty,
    required this.boughtCost,
    required this.soldQty,
    required this.soldCost,
    required this.realisedGainLoss,
    required this.balanceQty,
    required this.balanceRate,
    required this.balanceAmt,
    required this.marketRate,
    required this.marketAmt,
    required this.unrealisedGain,
  });

  String sl;
  String instrument;
  String boughtQty;
  String boughtCost;
  String soldQty;
  String soldCost;
  String realisedGainLoss;
  String balanceQty;
  String balanceRate;
  String balanceAmt;
  String marketRate;
  String marketAmt;
  String unrealisedGain;

  factory PortfolioDetailsMain.fromJson(Map<String, dynamic> json) =>
      PortfolioDetailsMain(
        sl: json["sl"],
        instrument: json["instrument"],
        boughtQty: json["boughtQty"],
        boughtCost: json["boughtCost"],
        soldQty: json["soldQty"],
        soldCost: json["soldCost"],
        realisedGainLoss: json["realisedGainLoss"],
        balanceQty: json["balanceQty"],
        balanceRate: json["balanceRate"],
        balanceAmt: json["balanceAmt"],
        marketRate: json["marketRate"],
        marketAmt: json["marketAmt"],
        unrealisedGain: json["unrealisedGain"],
      );

  Map<String, dynamic> toJson() => {
        "sl": sl,
        "instrument": instrument,
        "boughtQty": boughtQty,
        "boughtCost": boughtCost,
        "soldQty": soldQty,
        "soldCost": soldCost,
        "realisedGainLoss": realisedGainLoss,
        "balanceQty": balanceQty,
        "balanceRate": balanceRate,
        "balanceAmt": balanceAmt,
        "marketRate": marketRate,
        "marketAmt": marketAmt,
        "unrealisedGain": unrealisedGain,
      };
}

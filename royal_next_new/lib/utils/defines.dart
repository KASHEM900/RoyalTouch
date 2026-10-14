import 'package:flutter/material.dart';
// import 'package:flutter_any_logo/flutter_logo.dart'; // Temporarily commented out

class AppColors {
  static const Color primary = contentColorCyan;
  static const Color menuBackground = Color(0xFF090912);
  static const Color itemsBackground = Color(0xFF1B2339);
  static const Color pageBackground = Color(0xFF282E45);
  static const Color mainTextColor1 = Colors.white;
  static const Color mainTextColor2 = Colors.white70;
  static const Color mainTextColor3 = Colors.white38;
  static const Color mainGridLineColor = Colors.white10;
  static const Color borderColor = Colors.white54;
  static const Color gridLinesColor = Color(0x11FFFFFF);

  static const Color contentColorBlack = Colors.black;
  static const Color contentColorWhite = Colors.white;
  static const Color contentColorBlue = Color(0xFF2196F3);
  static const Color contentColorYellow = Color(0xFFFFC300);
  static const Color contentColorOrange = Color(0xFFFF683B);
  static const Color contentColorGreen = Color(0xFF3BFF49);
  static const Color contentColorPurple = Color(0xFF6E1BFF);
  static const Color contentColorPink = Color(0xFFFF3AF2);
  static const Color contentColorRed = Color(0xFFE80054);
  static const Color contentColorCyan = Color(0xFF50E4FF);
}

List<Color> colorsList = [
  AppColors.contentColorBlue,
  AppColors.contentColorPink,
  AppColors.contentColorGreen,
  AppColors.contentColorYellow,
  AppColors.contentColorOrange,
  AppColors.contentColorPurple,
  AppColors.contentColorRed,
  AppColors.contentColorCyan,
];

enum TabItem { Home, Reports, Service, Wallet, Notifications }

const String newsImagHero = "NewsImage";
const String newsContentHero = "NewsContent";

const String cryptoImagHero = "CryptoImage";
const String cryptoContentHero = "CryptoContent";

const String stockImagHero = "StockImage";
const String stockContentHero = "StockContent";

//enum NewsSection { General, Crypto, Stocks }

enum HomeSection { CodeList, Acknowledgement, AppliedIPO, RclBankAccount }

//enum CryptoSection { General, Hot, Favorite }

enum ReportsSection {
  Portfolio,
  LivePortfolio,
  Ledger,
  Confirmation,
  ReceivePayment,
  PortfolioDetails
}

enum WalletSection {
  OnlineDeposite,
  Withdraw,
  BulkWithdraw,
  RequisitionsStatus,
  CDBLPayment,
  PayCDBL
}

//enum ServiceSection { ApplyIPO, ApplyBulkIPO, IPOGenie, AppliedIPO }
enum ServiceSection {
  ApplyIPO,
  AddressUpdate,
  BankUpdate,
  MobileUpdate,
  EmailUpdate,
  ETINUpdate,
  NomineeUpdate,
  ApplyBulkIPO,
  IPOGenie
}

// ignore: constant_identifier_names
enum StocksSection { General, Hot, Favorite }

// ignore: constant_identifier_names
enum NewsItemType { Regular, Short }

// ignore: constant_identifier_names
enum AssetType { Stock, Crypto }

// ignore: non_constant_identifier_names
// Temporary placeholder for stock_icons_map
Map<String, Widget> stock_icons_map = {
  "AAPL": const Icon(Icons.apple),
  "MSFT": const Icon(Icons.window),
  "HPQ": const Icon(Icons.print),
  "UBER": const Icon(Icons.car_rental),
  "FB": const Icon(Icons.facebook),
  "GOOGL": const Icon(Icons.search),
  "MA": const Icon(Icons.credit_card),
  "INTC": const Icon(Icons.memory),
  "SIE": const Icon(Icons.electrical_services),
  "V": const Icon(Icons.credit_card),
  "HKG": const Icon(Icons.phone_android),
  "NFLX": const Icon(Icons.movie),
};

// ignore: non_constant_identifier_names
Map<String, IconData> crypto_icons_map = {
  "BTC": Icons.currency_bitcoin,
  "ETH": Icons.diamond,
  "XRP": Icons.waves,
  "LTC": Icons.toll,
  "ADA": Icons.account_balance,
  "ZEC": Icons.shield,
  "ARCH": Icons.architecture,
  "XAI": Icons.auto_awesome,
  "BCH": Icons.currency_bitcoin,
  "DOGE": Icons.pets,
};

// ignore: non_constant_identifier_names
Map<String, Color> crypto_color_map = {
  "BTC": AppColors.contentColorBlue,
  "ETH": AppColors.contentColorPink,
  "XRP": AppColors.contentColorGreen,
  "LTC": AppColors.contentColorYellow,
  "ADA": AppColors.contentColorOrange,
  "ZEC": AppColors.contentColorPurple,
  "ARCH": AppColors.contentColorRed,
  "XAI": AppColors.contentColorCyan,
  "BCH": AppColors.contentColorBlue,
  "DOGE": AppColors.contentColorPink,
};

// ignore: non_constant_identifier_names
Map<String, Color> stock_color_map = {
  "AAPL": AppColors.contentColorBlue,
  "MSFT": AppColors.contentColorPink,
  "HPQ": AppColors.contentColorGreen,
  "UBER": AppColors.contentColorYellow,
  "FB": AppColors.contentColorOrange,
  "GOOGL": AppColors.contentColorPurple,
  "MA": AppColors.contentColorRed,
  "INTC": AppColors.contentColorCyan,
  "SIE": AppColors.contentColorBlue,
  "V": AppColors.contentColorPink,
  "HKG": AppColors.contentColorGreen,
  "NFLX": AppColors.contentColorYellow,
};

// ignore: non_constant_identifier_names
Set<String> dark_stocks = {
  "AAPL",
  "HPQ",
  "UBER",
  "SIE",
  "HKG",
  "NFLX",
};

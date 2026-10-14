// class CryptoData {
//   List<CryptoCurrency> cryptocurrencies;

//   CryptoData({required this.cryptocurrencies});

//   factory CryptoData.fromJson(Map<String, dynamic> json) {
//     List<dynamic> cryptoList = json['cryptocurrencies'] ?? [];
//     List<CryptoCurrency> cryptoData = cryptoList
//         .map((crypto) => CryptoCurrency.fromJson(crypto))
//         .toList();

//     return CryptoData(cryptocurrencies: cryptoData);
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'cryptocurrencies': cryptocurrencies.map((crypto) => crypto.toJson()).toList(),
//     };
//   }
// }
class CryptoCurrency {
  String name;
  String code;
  double currentPrice;
  List<PriceHistoryEntry> priceHistory;

  CryptoCurrency({
    required this.name,
    required this.code,
    required this.currentPrice,
    required this.priceHistory,
  });

  factory CryptoCurrency.fromJson(Map<String, dynamic> json) {
    List<dynamic> historyList = json['price_history'] ?? [];
    List<PriceHistoryEntry> historyData = historyList
        .map((history) => PriceHistoryEntry.fromJson(history))
        .toList();

    return CryptoCurrency(
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      currentPrice: json['current_price'] ?? 0.0,
      priceHistory: historyData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'code': code,
      'current_price': currentPrice,
      'price_history': priceHistory.map((entry) => entry.toJson()).toList(),
    };
  }
}

class PriceHistoryEntry {
  String timestamp;
  double price;

  PriceHistoryEntry({required this.timestamp, required this.price});

  factory PriceHistoryEntry.fromJson(Map<String, dynamic> json) {
    return PriceHistoryEntry(
      timestamp: json['timestamp'] ?? '',
      price: json['price'] ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp,
      'price': price,
    };
  }
}

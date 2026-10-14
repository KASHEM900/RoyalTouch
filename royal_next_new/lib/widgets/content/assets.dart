class Asset {
  final String name;
  final String code;
  final String type;
  final double amount;
  final List<PriceHistoryEntry> priceHistory;

  Asset({
    required this.name,
    required this.code,
    required this.type,
    required this.amount,
    required this.priceHistory,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      name: json['name'],
      code: json['code'],
      type: json['type'],
      amount: json['amount'].toDouble(),
      priceHistory: List<PriceHistoryEntry>.from(
        json['price_history'].map((entry) => PriceHistoryEntry.fromJson(entry)),
      ),
    );
  }
}

class PriceHistoryEntry {
  final String timestamp;
  final double price;

  PriceHistoryEntry({
    required this.timestamp,
    required this.price,
  });

  factory PriceHistoryEntry.fromJson(Map<String, dynamic> json) {
    return PriceHistoryEntry(
      timestamp: json['timestamp'],
      price: json['price'].toDouble(),
    );
  }
}

// void main() {
//   // Example usage:
//   final jsonString = '''
//     {
//       "stocks": [
//         {
//           "name": "Apple Inc.",
//           "code": "AAPL",
//           "price": 150.00,
//           "price_history": [
//             {"timestamp": "2024-01-21T09:00:00", "price": 148.50},
//             {"timestamp": "2024-01-21T10:00:00", "price": 149.20},
//             // ... (additional history entries)
//           ]
//         },
//         // ... (additional stocks)
//       ]
//     }
//   ''';

//   Map<String, dynamic> jsonData = json.decode(jsonString);
//   List<Stock> stocks = List<Stock>.from(jsonData['stocks'].map((stock) => Stock.fromJson(stock)));

//   // Now you can use the 'stocks' list in your Flutter app.
//   // For example, you can display stock information in a ListView.
// }

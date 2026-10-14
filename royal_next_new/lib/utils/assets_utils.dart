import 'package:flutter/services.dart' show rootBundle;
import 'package:royal_next_app/utils/defines.dart';

Future<String> loadAsset(TabItem item) async {
  switch (item) {
    case TabItem.Home:
      return await rootBundle.loadString('assets/data/news.json');
    case TabItem.Reports:
      return await rootBundle.loadString('assets/data/crypto.json');
    case TabItem.Service:
      return await rootBundle.loadString('assets/data/stocks.json');
    case TabItem.Wallet:
      return await rootBundle.loadString('assets/data/assets.json');
    case TabItem.Notifications:
      return await rootBundle.loadString('assets/data/notifications.json');
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/assets_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/notification.dart';

int instance_counter = 0;

class ThemeProvider with ChangeNotifier {
  bool _theme_is_light = true;
  bool get theme_is_light => _theme_is_light;

  toggle_theme() {
    _theme_is_light = !_theme_is_light;
    notifyListeners();
  }
}

class PageIndexProvider with ChangeNotifier {
  int _finance_app_page_index = 0;
  int get finance_app_bg_index => _finance_app_page_index;
  set_finance_app_page_index(int finance_app_bg_index) {
    _finance_app_page_index = finance_app_bg_index;
    notifyListeners();
  }
}

class LoginStageIndexProvider with ChangeNotifier {
  int _finance_app_login_stage_index = 0;
  int get finance_app_login_stage_index => _finance_app_login_stage_index;
  set_finance_app_login_stage_index(int finance_app_login_stage_index) {
    _finance_app_login_stage_index = finance_app_login_stage_index;
    notifyListeners();
  }
}

class NewsSectionProvider with ChangeNotifier {
  int _finance_app_news_section = 0;
  int get finance_app_news_section => _finance_app_news_section;
  set_finance_app_news_section(int finance_app_news_section) {
    _finance_app_news_section = finance_app_news_section;
    notifyListeners();
  }
}

class WaletServiceProvider with ChangeNotifier {
  int _finance_app_news1_section = 0;
  int get finance_app_news1_section => _finance_app_news1_section;
  set_finance_app_news1_section(int finance_app_news1_section) {
    _finance_app_news1_section = finance_app_news1_section;
    notifyListeners();
  }
}

class CryptoSectionProvider with ChangeNotifier {
  int _finance_app_crypto_section = 0;
  int get finance_app_crypto_section => _finance_app_crypto_section;
  set_finance_app_crypto_section(int finance_app_crypto_section) {

    _finance_app_crypto_section = finance_app_crypto_section;
    //_finance_app_crypto_section = 2;
    notifyListeners();
  }
}

class StocksSectionProvider with ChangeNotifier {
  int _finance_app_stocks_section = 0;
  int get finance_app_stocks_section => _finance_app_stocks_section;
  set_finance_app_stocks_section(int finance_app_stocks_section) {
    _finance_app_stocks_section = finance_app_stocks_section;
    notifyListeners();
  }
}

class StocksFavoriteProvider with ChangeNotifier {
  final StreamController<List<String>> _favorites_controller_stocks =
      StreamController<List<String>>.broadcast();
  Set<String> _favorites_stocks = {};
  bool is_favorite_stocks(String code) {
    return _favorites_stocks.contains(code);
  }

  void toggle_favorite_stocks(String code) {
    if (!_favorites_stocks.contains(code)) {
      _favorites_stocks.add(code);
    } else {
      _favorites_stocks.remove(code);
    }
    _favorites_controller_stocks.add(_favorites_stocks.toList());
    notifyListeners();
  }

  Stream<List<String>> listen_to_favorites_stocks() {
    return _favorites_controller_stocks.stream.asBroadcastStream();
  }
}

class CryptoFavoriteProvider with ChangeNotifier {
  final StreamController<List<String>> _favorites_controller_cryptos =
      StreamController<List<String>>.broadcast();
  Set<String> _favorites_cryptos = {'BTC', 'LTC', 'XRP'};
  bool is_favorite_cryptos(String code) {
    return _favorites_cryptos.contains(code);
  }

  void toggle_favorite_cryptos(String code) {
    if (!_favorites_cryptos.contains(code)) {
      _favorites_cryptos.add(code);
    } else {
      _favorites_cryptos.remove(code);
    }
    _favorites_controller_cryptos.add(_favorites_cryptos.toList());
    notifyListeners();
  }

  Stream<List<String>> listen_to_favorites_cryptos() {
    return _favorites_controller_cryptos.stream.asBroadcastStream();
  }
}

class NotificationsProvider with ChangeNotifier {
  final StreamController<List<NotificationItemData>>
      _favorites_controller_cryptos =
      StreamController<List<NotificationItemData>>.broadcast();
  Map<int, NotificationItemData> _notifications = {};

  NotificationsProvider() {
    loadAsset(TabItem.Notifications).then((String contents) {
      final data = json.decode(contents);
      var items = (data["items"] as List<dynamic>);
      var index = 0;
      for (var item in items) {
        var notif_data = NotificationItemData.fromJson(item);
        _notifications[index++] = notif_data;
      }
      _favorites_controller_cryptos.add(_notifications.values.toList());
    });
  }

  void remove_notification(int index) {
    if (_notifications.keys.contains(index)) {
      _notifications.remove(index);
    }
    _favorites_controller_cryptos.add(_notifications.values.toList());
  }

  Stream<List<NotificationItemData>> listen_to_notifications() {
    return _favorites_controller_cryptos.stream.asBroadcastStream();
  }
}

class AppState with ChangeNotifier {
  AppState() {
    initMarketPriceMaker();
  }

  List<String> stocks = [];
  List<String> cryptos = [];
  Map<String, double> market = {};
  Map<String, double> percentages = {};

  bool _is_market_ready = false;

  //Getters
  bool get is_market_ready => _is_market_ready;

  //Setters
  set_is_market_ready(bool is_market_ready) {
    _is_market_ready = is_market_ready;
    notifyListeners();
  }

  Stream<Map<String, dynamic>> timedItem(TabItem item, Duration interval,
      [int? maxCount, Set<String>? filter]) {
    late StreamController<Map<String, dynamic>> controller;
    Timer? timer;
    int counter = 0;
    List<dynamic> items = [];

    void tick(_) {
      if (items.isEmpty) return;
      controller.add(items[counter %
          items.length]); // Ask stream to send counter values as event.
      counter++;
      if (counter == maxCount) {
        items.clear();
        timer?.cancel();
        controller.close(); // Ask stream to shut down and tell listeners.
      }
    }

    void startTimer() {
      loadAsset(item).then((String contents) {
        final data = json.decode(contents);
        if (filter != null) {
          var all_items = (data["items"] as List<dynamic>);
          for (var item in all_items) {
            if (filter.contains(item["code"])) {
              items.add(item);
            }
          }
        } else {
          items = (data["items"] as List<dynamic>);
        }
      });
      timer = Timer.periodic(interval, tick);
    }

    void stopTimer() {
      items.clear();
      timer?.cancel();
      timer = null;
    }

    controller = StreamController<Map<String, dynamic>>(
        onListen: startTimer,
        onPause: stopTimer,
        onResume: startTimer,
        onCancel: stopTimer);

    return controller.stream;
  }

  Stream<double> timedBalance(Duration interval, [int? maxCount]) {
    late StreamController<double> controller;
    Timer? timer;
    int counter = 0;
    List<dynamic> items = [];

    double calcBalance() {
      double balance = 0.0;
      for (final item in items) {
        balance += item["amount"] * market[item["code"]]!;
      }
      return balance;
    }

    void tick(_) {
      final balance = calcBalance();
      controller.add(balance); // Ask stream to send counter values as event.
      counter++;
      if (counter == maxCount) {
        items.clear();
        timer?.cancel();
        controller.close(); // Ask stream to shut down and tell listeners.
      }
    }

    void startTimer() {
      loadAsset(TabItem.Wallet).then((String contents) {
        final data = json.decode(contents);
        items = (data["items"] as List<dynamic>);
      });
      timer = Timer.periodic(interval, tick);
    }

    void stopTimer() {
      items.clear();
      timer?.cancel();
      timer = null;
    }

    controller = StreamController<double>(
        onListen: startTimer,
        onPause: stopTimer,
        onResume: startTimer,
        onCancel: stopTimer);

    return controller.stream.asBroadcastStream();
  }

  Stream<List<MapEntry<String, double>>> timedBestDeals(Duration interval,
      [int? maxCount, Set<String>? filter]) {
    late StreamController<List<MapEntry<String, double>>> controller;
    Timer? timer;
    int counter = 0;

    List<MapEntry<String, double>> getBestDeals() {
      List<MapEntry<String, double>> sortByPercentage = List.from(
          percentages.entries.toList()
            ..sort((e1, e2) => e2.value.compareTo(e1.value)));
      return sortByPercentage;
    }

    void tick(_) {
      final res = getBestDeals();
      if (filter != null) {
        List<MapEntry<String, double>> filtered_res = [];
        for (var deal in res) {
          if (filter.contains(deal.key)) {
            filtered_res.add(deal);
          }
        }
        controller
            .add(filtered_res); // Ask stream to send counter values as event.
      } else {
        controller.add(res); // Ask stream to send counter values as event.
      }
      counter++;
      if (counter == maxCount) {
        timer?.cancel();
        controller.close(); // Ask stream to shut down and tell listeners.
      }
    }

    void startTimer() {
      timer = Timer.periodic(interval, tick);
    }

    void stopTimer() {
      timer?.cancel();
      timer = null;
    }

    controller = StreamController<List<MapEntry<String, double>>>(
        onListen: startTimer,
        onPause: stopTimer,
        onResume: startTimer,
        onCancel: stopTimer);

    return controller.stream.asBroadcastStream();
  }

  Stream<double> getMarketPriceListener(String code) {
    late StreamController<double> controller;
    Timer? timer;
    int counter = 0;
    const int maxCount = 500;
    const Duration interval = Duration(milliseconds: 5000);
    void tick(_) {
      counter++;
      controller
          .add(market[code]!); // Ask stream to send counter values as event.
      if (counter == maxCount) {
        timer?.cancel();
        controller.close(); // Ask stream to shut down and tell listeners.
      }
    }

    void startTimer() {
      timer = Timer.periodic(interval, tick);
    }

    void stopTimer() {
      timer?.cancel();
      timer = null;
    }

    controller = StreamController<double>(
        onListen: startTimer,
        onPause: stopTimer,
        onResume: startTimer,
        onCancel: stopTimer);

    return controller.stream.asBroadcastStream();
  }

  Future<List<dynamic>> getAllItems(TabItem item) async {
    List<dynamic> items;
    String contents = await loadAsset(item);
    final data = json.decode(contents);
    items = (data["items"] as List<dynamic>);
    return items;
  }

  void initMarketPriceMaker() {
    if (_is_market_ready) return;

    Timer? timer;
    int counter = 0;
    const int maxCount = 500;
    const Duration interval = Duration(milliseconds: 5000);
    List<dynamic> stocks_list = [];
    List<dynamic> cryptos_list = [];
    void updatePrices() {
      // Iterate through the map and update each crypto's price
      market.forEach((code, currentPrice) {
        // Calculate a new random price within the specified range
        double percentageChange = (Random().nextDouble() * 0.2) - 0.1;
        double newPrice = currentPrice * (1 + percentageChange);
        // Update the map with the new price
        percentages[code] = ((newPrice - market[code]!) / market[code]!) * 100;
        market[code] = newPrice;
      });
    }

    void tick(_) {
      counter++;
      updatePrices();
      if (counter == maxCount) {
        timer?.cancel();
      }
    }

    void startTimer() {
      loadAsset(TabItem.Service).then((String contents_stocks) {
        final data_stocks = json.decode(contents_stocks);
        stocks_list = (data_stocks["items"] as List<dynamic>);
      }).then((value) {
        loadAsset(TabItem.Reports).then((String contents_crypto) {
          final data_crypto = json.decode(contents_crypto);
          cryptos_list = (data_crypto["items"] as List<dynamic>);
        }).then((value) {
          for (var stock in stocks_list) {
            market[stock['code']] = stock['price'];
            percentages[stock['code']] = 0;
            stocks.add(stock['code']);
          }
          for (var crypto in cryptos_list) {
            market[crypto['code']] = crypto['current_price'];
            percentages[crypto['code']] = 0;
            cryptos.add(crypto['code']);
          }
          timer = Timer.periodic(interval, tick);
        }).then((value) {
          set_is_market_ready(true);
        });
      });
    }

    void stopTimer() {
      timer?.cancel();
      timer = null;
    }

    startTimer();
  }
}

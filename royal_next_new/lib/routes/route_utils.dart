import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/widgets/Items/news_item_large.dart';
import 'package:royal_next_app/widgets/content/article.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:royal_next_app/widgets/items/crypto_item_large.dart';
import 'package:royal_next_app/widgets/items/stock_item_large.dart';

Route createNewsRoute(int idx, Article article) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => NewsItemLarge(
      idx: idx,
      article: article,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = 0.0;
      const end = 1.0;
      final tween = Tween(begin: begin, end: end);
      final offsetAnimation = animation.drive(tween);

      return FadeTransition(
        opacity: offsetAnimation,
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 500),
  );
}

Route createCryptoRoute(int idx, CryptoCurrency crypto) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) =>
        ChangeNotifierProvider(
      create: (context) => CryptoSectionProvider(),
      child: CryptoItemLarge(
        idx: idx,
        crypto: crypto,
      ),
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = 0.0;
      const end = 1.0;
      final tween = Tween(begin: begin, end: end);
      final offsetAnimation = animation.drive(tween);

      return FadeTransition(
        opacity: offsetAnimation,
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 500),
  );
}

Route createStockRoute(int idx, Stock stock) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) =>
        ChangeNotifierProvider(
      create: (context) => StocksSectionProvider(),
      child: StocksItemLarge(
        idx: idx,
        stock: stock,
      ),
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = 0.0;
      const end = 1.0;
      final tween = Tween(begin: begin, end: end);
      final offsetAnimation = animation.drive(tween);

      return FadeTransition(
        opacity: offsetAnimation,
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 500),
  );
}

const firstRoute = ("Home", Icons.home);
const secondRoute = ("Reports", Icons.description);
const thirdRoute = ("Service", Icons.dns);
const forthRoute = ("Wallet", Icons.wallet_sharp);
const fifthRoute = ("Notifications", Icons.notifications);

String getRouteName(int pageIndex) {
  String result = '';
  switch (pageIndex) {
    case 0:
      {
        result = firstRoute.$1;
        break;
      }
    case 1:
      {
        result = secondRoute.$1;
        break;
      }
    case 2:
      {
        result = thirdRoute.$1;
        break;
      }
    case 3:
      {
        result = forthRoute.$1;
        break;
      }
    case 4:
      {
        result = fifthRoute.$1;
        break;
      }
  }
  return result;
}

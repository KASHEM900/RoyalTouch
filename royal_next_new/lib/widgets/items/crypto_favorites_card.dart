import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/controller/marketStatController.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/assets_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/crypto_mini_card.dart';

class CryptosFavoritesCard extends StatefulWidget {
  const CryptosFavoritesCard({
    super.key,
  });

  @override
  State<CryptosFavoritesCard> createState() => _CryptosFavoritesCardState();
}

class _CryptosFavoritesCardState extends State<CryptosFavoritesCard> {
  List<dynamic> items = [];
  Map<String, CryptoCurrency> cryptos = {};
  List<CryptoCurrency> favorite_cryptos = [];


  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Object>(
        future: loadAsset(TabItem.Reports),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(
                child: CustomCircularProgressIndicator(
              logo: Image.asset('assets/logo/icon.png'),
              strokeWidth: 4.0,
              color1: Colors.blue,
              color2: Colors.red,
            ));
          }
          if (snapshot.data != null) {
            final data = json.decode(snapshot.data! as String);
            items = (data["items"] as List<dynamic>);
            for (var item in items) {
              var crypto =
                  CryptoCurrency.fromJson(item! as Map<String, dynamic>);
              cryptos[crypto.code] = crypto;
            }
          }
          return StreamBuilder<Object>(
              initialData: ['BTC', 'LTC', 'XRP'],
              stream: context
                  .read<CryptoFavoriteProvider>()
                  .listen_to_favorites_cryptos()
                  .asBroadcastStream(),
              builder: (context, snapshot) {
                if (snapshot.data != null) {
                  favorite_cryptos.clear();
                  for (String code in snapshot.data as List<String>) {
                    favorite_cryptos.add(cryptos[code]!);
                  }
                }
                return DefaultTabController(
                    length: favorite_cryptos.length,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: FittedText(
                              child: Text(
                                "Favorites",
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                    fontSize: 15,
                                    fontWeight: FontWeight.normal),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: favorite_cryptos.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const FittedText(
                                          child: Text("Select Your Favorites")),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      Icon(
                                        Icons.favorite,
                                        color: calculateShade(Colors.red, 700),
                                      ),
                                    ],
                                  ),
                                )
                              : TabBarView(
                                  children: favorite_cryptos
                                      .map((c) => CryptoMiniCard(
                                            crypto: c,
                                           // item: items[0],
                                          ))
                                      .toList()),
                        ),
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: favorite_cryptos.isEmpty
                                  ? Container()
                                  : TabPageSelector(
                                      selectedColor:
                                          Theme.of(context).colorScheme.primary,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withOpacity(0.2),
                                      borderStyle: BorderStyle.none,
                                      indicatorSize: 10,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ));
              });
        });
  }
}

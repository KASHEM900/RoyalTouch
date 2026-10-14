import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/crypto_item.dart';

class CryptoFavorite extends StatefulWidget {
  const CryptoFavorite({
    super.key,
    required this.navigatorKey,
  });
  final GlobalKey<NavigatorState> navigatorKey;
  @override
  State<CryptoFavorite> createState() => _CryptoFavoriteState();
}

class _CryptoFavoriteState extends State<CryptoFavorite> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  final Map<String, CryptoCurrency> _cryptos = {};
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: context.read<AppState>().getAllItems(TabItem.Reports),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return SliverToBoxAdapter(
                child: Center(
                    child: CustomCircularProgressIndicator(
              logo: Image.asset('assets/logo/icon.png'),
              strokeWidth: 4.0,
              color1: Colors.blue,
              color2: Colors.red,
            )));
          }
          if (snapshot.data != null) {
            for (var item in snapshot.data as List<dynamic>) {
              var crypto =
                  CryptoCurrency.fromJson(item as Map<String, dynamic>);
              _cryptos[crypto.code] = crypto;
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
                  clear();
                  for (String code in snapshot.data as List<String>) {
                    var index = _listItems.length;
                    _listItems.add(CryptoItem(
                        section: "Favorite",
                        idx: index,
                        navigatorKey: widget.navigatorKey,
                        crypto: _cryptos[code]!));
                    _listKey.currentState?.insertItem(_listItems.length - 1);
                  }
                }
                return _listItems.isEmpty
                    ?  SliverToBoxAdapter(
                        child: Center(
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: CustomCircularProgressIndicator(
                              logo: Image.asset('assets/logo/icon.png'),
                              strokeWidth: 4.0,
                              color1: Colors.blue,
                              color2: Colors.red,
                            ),
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.only(
                          bottom: 16,
                          left: 16,
                          right: 16,
                        ),
                        sliver: SliverAnimatedList(
                          key: _listKey,
                          initialItemCount: _listItems.length,
                          itemBuilder: (context, index, animation) {
                            return FadeTransition(
                              opacity: CurvedAnimation(
                                curve: Curves.easeIn,
                                parent: animation,
                              ).drive((Tween<double>(
                                begin: 0.0,
                                end: 1.0,
                              ))),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: _listItems[index],
                              ),
                            );
                          },
                        ),
                      );
              });
        });
  }

  void clear() {
    if (_listKey.currentState != null) {
      for (int i = 0; i < _listItems.length; i++) {
        _listKey.currentState!.removeItem(
          0,
          (context, animation) => Container(),
          duration: const Duration(milliseconds: 300),
        );
      }
    }
    _listItems.clear();
  }
}

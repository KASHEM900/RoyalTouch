import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/assets.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class SwapForm extends StatefulWidget {
  String? selected;
  SwapForm({super.key, this.selected});
  @override
  _SwapFormState createState() => _SwapFormState();
}

class _SwapFormState extends State<SwapForm> {
  late String _selectedItemSource;
  late String _selectedItemTarget;

  List<Stock> stocks = [];
  List<CryptoCurrency> cryptos = [];
  List<Asset> assets = [];

  List<DropdownMenuItem<String>> _dropdownItemsSource = [];
  List<DropdownMenuItem<String>> _dropdownItemsTarget = [];

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: context.read<AppState>().getAllItems(TabItem.Service),
        builder: (context, snapshot) {
          if (snapshot.data == null) {
            return  Center(
              child: CustomCircularProgressIndicator(
                logo: Image.asset('assets/logo/icon.png'),
                strokeWidth: 4.0,
                color1: Colors.blue,
                color2: Colors.red,
              ),
            );
          }
          stocks.clear();
          for (var stock in snapshot.data as List<dynamic>) {
            var stock_item = Stock.fromJson(stock as Map<String, dynamic>);
            stocks.add(stock_item);
          }
          return FutureBuilder(
              future: context.read<AppState>().getAllItems(TabItem.Reports),
              builder: (context, snapshot) {
                if (snapshot.data == null) {
                  return Center(
                    child: CustomCircularProgressIndicator(
                      logo: Image.asset('assets/logo/icon.png'),
                      strokeWidth: 4.0,
                      color1: Colors.blue,
                      color2: Colors.red,
                    ),
                  );
                }
                cryptos.clear();
                for (var crypto in snapshot.data as List<dynamic>) {
                  var crypto_item =
                      CryptoCurrency.fromJson(crypto as Map<String, dynamic>);
                  cryptos.add(crypto_item);
                }

                _dropdownItemsTarget.clear();
                for (var stock_item in stocks) {
                  _dropdownItemsTarget.add(DropdownMenuItem(
                    value: stock_item.code,
                    child: Row(
                      children: [
                        Text(stock_item.code),
                      ],
                    ),
                  ));
                }
                for (var crypto_item in cryptos) {
                  _dropdownItemsTarget.add(DropdownMenuItem(
                    value: crypto_item.code,
                    child: Row(
                      children: [
                        Text(crypto_item.code),
                      ],
                    ),
                  ));
                }

                _selectedItemTarget = _dropdownItemsTarget.first.value!;
                return FutureBuilder(
                    future:
                        context.read<AppState>().getAllItems(TabItem.Wallet),
                    builder: (context, snapshot) {
                      if (snapshot.data == null) {
                        return Center(
                            child: CustomCircularProgressIndicator(
                          logo: Image.asset('assets/logo/icon.png'),
                          strokeWidth: 4.0,
                          color1: Colors.blue,
                          color2: Colors.red,
                        ));
                      }
                      assets.clear();
                      for (var asset in snapshot.data as List<dynamic>) {
                        assets
                            .add(Asset.fromJson(asset as Map<String, dynamic>));
                      }
                      _dropdownItemsSource.clear();
                      for (var asset_item in assets) {
                        _dropdownItemsSource.add(DropdownMenuItem(
                          value: asset_item.code,
                          child: Row(
                            children: [
                              Text(asset_item.code),
                            ],
                          ),
                        ));
                      }
                      _selectedItemSource =
                          widget.selected ?? _dropdownItemsSource.first.value!;
                      return Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: <Widget>[
                            Row(
                              children: [
                                const Expanded(
                                    flex: 1,
                                    child: FittedText(
                                      child: Text("Source"),
                                    )),
                                Expanded(
                                  flex: 4,
                                  child: DropdownButtonFormField(
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(10.0),
                                        ),
                                      ),
                                      filled: false,
                                    ),
                                    value: _selectedItemSource,
                                    items: _dropdownItemsSource,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedItemSource = value!;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                const Expanded(
                                    flex: 1,
                                    child: FittedText(
                                      child: Text("Target"),
                                    )),
                                Expanded(
                                  flex: 4,
                                  child: DropdownButtonFormField(
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(10.0),
                                        ),
                                      ),
                                      filled: false,
                                    ),
                                    value: _selectedItemTarget,
                                    items: _dropdownItemsTarget,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedItemTarget = value!;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 80),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                              ),
                              child: Text(
                                'Done',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary),
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      );
                    });
              });
        });
  }
}

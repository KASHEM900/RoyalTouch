import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class BuyForm extends StatefulWidget {
  String? selected;
  BuyForm({super.key, this.selected});
  @override
  _BuyFormState createState() => _BuyFormState();
}

class _BuyFormState extends State<BuyForm> {
  late String _selectedItem;
  late int _numberInput;

  List<Stock> stocks = [];
  List<CryptoCurrency> cryptos = [];

  List<DropdownMenuItem<String>> _dropdownItems = [];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: FutureBuilder(
          future: context.read<AppState>().getAllItems(TabItem.Service),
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

                  _dropdownItems.clear();
                  for (var stock_item in stocks) {
                    _dropdownItems.add(DropdownMenuItem(
                      value: stock_item.code,
                      child: Row(
                        children: [
                          Text(stock_item.code),
                        ],
                      ),
                    ));
                  }
                  for (var crypto_item in cryptos) {
                    _dropdownItems.add(DropdownMenuItem(
                      value: crypto_item.code,
                      child: Row(
                        children: [
                          Text(crypto_item.code),
                        ],
                      ),
                    ));
                  }

                  _selectedItem =
                      widget.selected ?? _dropdownItems.first.value!;
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: [
                            Expanded(
                                flex: 1,
                                child: FittedText(
                                  child: Text("Product"),
                                )),
                            Expanded(
                              flex: 4,
                              child: DropdownButtonFormField(
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: const BorderRadius.all(
                                      const Radius.circular(10.0),
                                    ),
                                  ),
                                  filled: false,
                                ),
                                value: _selectedItem,
                                items: _dropdownItems,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedItem = value!;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                                flex: 1,
                                child: FittedText(
                                  child: Text("Amount"),
                                )),
                            Expanded(
                              flex: 4,
                              child: TextFormField(
                                keyboardType: TextInputType.number,
                                onChanged: (value) {
                                  setState(() {
                                    _numberInput = int.tryParse(value)!;
                                  });
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Enter a number',
                                  border: OutlineInputBorder(
                                    borderRadius: const BorderRadius.all(
                                      const Radius.circular(10.0),
                                    ),
                                  ),
                                ),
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
                                color: Theme.of(context).colorScheme.onPrimary),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  );
                });
          }),
    );
  }
}

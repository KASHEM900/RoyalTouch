import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/assets.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class SellForm extends StatefulWidget {
  String? selected;
  SellForm({super.key, this.selected});
  @override
  _SellFormState createState() => _SellFormState();
}

class _SellFormState extends State<SellForm> {
  late String _selectedItem;
  late int _numberInput;
  List<DropdownMenuItem<String>> _dropdownItems = [];
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: FutureBuilder(
          future: context.read<AppState>().getAllItems(TabItem.Wallet),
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
            _dropdownItems.clear();
            for (var asset in snapshot.data as List<dynamic>) {
              var asset_item = Asset.fromJson(asset as Map<String, dynamic>);
              _dropdownItems.add(DropdownMenuItem(
                value: asset_item.code,
                child: Row(
                  children: [
                    Text(asset_item.code),
                  ],
                ),
              ));
            }
            _selectedItem = widget.selected ?? _dropdownItems.first.value!;
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: <Widget>[
                  Row(
                    children: [
                      Expanded(
                          flex: 1,
                          child: FittedText(
                            child: Text("Asset"),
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
                      backgroundColor: Theme.of(context).colorScheme.primary,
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
          }),
    );
  }
}

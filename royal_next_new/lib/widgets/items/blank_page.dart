// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/IpoController.dart';
import 'package:royal_next_app/helper/CustomColors.dart';
import 'package:royal_next_app/model/ipo_detail_model.dart';

class BlankPage extends StatefulWidget {
  const BlankPage({Key? key}) : super(key: key);

  @override
  State<BlankPage> createState() => _blabkPageState();
}

class _blabkPageState extends State<BlankPage> {
  IpoController _controller = Get.find();
  TextEditingController editingController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  late double ledgerBal;
  late String amount;

  @override
  void didChangeDependencies() {
    _controller = Get.put(IpoController());
    super.didChangeDependencies();
  }

  @override
  void initState() {
    //_controller.fetchIpoDetail(widget.name);
    _controller.fetchLedgerBal();
    super.initState();
  }

  @override
  void dispose() {
    _controller.updatePrice(0);
    _controller.updateLot(1);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Apply IPO"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: Obx(() {
            if (_controller.isIpoDetailLoading.value &&
                _controller.ledgerLoading.value) {
              return const Center(child: CircularProgressIndicator());
            } else {
              IpoDetailModel detail = _controller.ipoDetails[0];
              ledgerBal = _controller.ledgerBal.value.ledgerBalance;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DataTable(
                    columnSpacing: 5,
                    headingRowHeight: 4,
                    dataRowMinHeight: double.parse('10'),
                    columns: const [
                      DataColumn(label: Text("")),
                      DataColumn(label: Text("")),
                    ],
                    rows: [
                      DataRow(cells: [
                        const DataCell(Text('Company Name')),
                        DataCell(Text(detail.ipocName)),
                      ]),
                      DataRow(cells: [
                        const DataCell(Text('IPO Name')),
                        DataCell(Text(detail.ipocName)),
                      ]),
                      DataRow(cells: [
                        const DataCell(Text('Lot Size')),
                        DataCell(Text(_controller.finaLot.value > 0
                            ? _controller.finaLot.toString()
                            : detail.lotSize)),
                      ]),
                      DataRow(cells: [
                        const DataCell(Text('Price')),
                        DataCell(Text(detail.price)),
                      ]),
                      DataRow(cells: [
                        const DataCell(Text('Start Date')),
                        DataCell(Text(detail.startDate)),
                      ]),
                      DataRow(cells: [
                        const DataCell(Text('End Date')),
                        DataCell(Text(detail.endDate)),
                      ]),
                      DataRow(cells: [
                        const DataCell(Text('Total Price')),
                        DataCell(
                          Text(
                            _controller.finalPrice.value > 0
                                ? _controller.finalPrice.toString()
                                : detail.tPrice,
                          ),
                        ),
                      ]),
                    ],
                  ),
                  const Divider(height: 2, thickness: 1),
                  Padding(
                    padding: const EdgeInsets.only(left: 32.0, top: 32.0),
                    child: Text(
                      '${AppConstants.sharedPreference.read("selectedUserName")} '
                      '(${AppConstants.sharedPreference.read("aCode")})',
                      style: TextStyle(
                          fontSize: 15,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 32.0, top: 8.0),
                    child: Text('Ledger Balance: ${ledgerBal.toString()}'),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: 32, right: 32, bottom: 32, top: 16),
                    child: Form(
                      key: _formKey,
                      child: DropdownButtonFormField(
                        validator: (int? value) {
                          return value! > ledgerBal.toInt()
                              ? 'Insufficient Balance '
                              : null;
                        },
                        isDense: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 12.0, horizontal: 12.0),
                          border: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(25)),
                          ),
                          hintText: 'Select Total Amount',
                          prefixText: "৳ ",
                          hintStyle: TextStyle(
                              color: CustomColors.TextColor.withOpacity(0.5)),
                        ),
                        items: [10000]
                            .map(
                              (label) => DropdownMenuItem(
                                value: label,
                                child: Text(label.toString()),
                              ),
                            )
                            .toList(),
                        onChanged: (int? value) {
                          _controller.updatePrice(value!);
                          _controller.updateLot(
                              int.parse(_controller.ipoDetails[0].price));
                          _formKey.currentState!.validate();
                          amount = value.toString();
                        },
                      ),
                    ),
                  ),
                  Center(
                    child: ButtonTheme(
                      height: 48,
                      minWidth: 250,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 4.0,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _controller.applyOnlineIpo(detail.ipoName,
                                ledgerBal.toString(), amount, false);
                          }
                        },
                        child: const Text(
                          "APPLY",
                          style: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1.5,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
          }),
        ),
      ),
    );
  }
}

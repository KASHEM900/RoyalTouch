import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/cdbl_payment_controller.dart';
import 'package:royal_next_app/model/cdbl_bulk_model.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:intl/intl.dart';

class CheckBoxInListView extends StatefulWidget {
  final TextEditingController textEditingController;

  const CheckBoxInListView(this.textEditingController, {super.key});

  @override
  _CheckBoxInListViewState createState() => _CheckBoxInListViewState();
}

class _CheckBoxInListViewState extends State<CheckBoxInListView> {
  final CdblPaymentController _controller = Get.find<CdblPaymentController>();

  int amount = 5;
  int counter = 0;

  final RxSet<String> selectedRcodes = <String>{}.obs;

  late CdblBulkModel _cdblBulkModel;

  final List<CdblBulkReceive> _list = [];

  @override
  void initState() {
    super.initState();

    try {
      final bulkUserCodesData =
          AppConstants.sharedPreference.read('bulkUserCodes');
      if (bulkUserCodesData != null &&
          bulkUserCodesData.toString().isNotEmpty) {
        _controller.cdbBulkUserList
            .assignAll(userCodesFromJson(bulkUserCodesData.toString()));
      }
    } catch (_) {
      _controller.cdbBulkUserList.clear();
    }

    if (_controller.cdbBulkUserList.isEmpty &&
        !_controller.isCdblBulkLoading.value) {
      _controller.fetchCdblBulkReceive();
    }
  }

  @override
  Widget build(BuildContext context) {
    String startYear;
    String currYear = DateFormat('y').format(DateTime(DateTime.now().year));
    var pascalDate =
        DateFormat('MM/dd/yyyy').format(DateTime(DateTime.now().year, 7, 1));
    var currentDate = DateFormat('MM/dd/yyyy').format(DateTime.now());

    if (currentDate.compareTo(pascalDate) > 0) {
      startYear = DateFormat('y').format(DateTime(DateTime.now().year));
    } else {
      startYear = DateFormat('y').format(DateTime(DateTime.now().year - 1));
    }

    //print(startYear);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Select an account for payment:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        Obx(
          () {
            final users = _controller.cdbBulkUserList;
            if (_controller.isCdblBulkLoading.value) {
              return const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (users.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Center(child: Text('No accounts available yet.')),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _controller.fetchCdblBulkReceive,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final isSelected = selectedRcodes.contains(user.rCode);
                return Material(
                  color: Colors.transparent,
                  child: CheckboxListTile(
                    title: Text('${user.name} (${user.rCode})'),
                    controlAffinity: ListTileControlAffinity.leading,
                    value: isSelected,
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() {
                        if (val) {
                          selectedRcodes.add(user.rCode);
                          counter++;
                        } else {
                          selectedRcodes.remove(user.rCode);
                          if (counter > 0) counter--;
                        }

                        final newAmount = (150 * counter).toString();

                        if (val) {
                          _list.add(CdblBulkReceive(
                            rCode: user.rCode,
                            name: user.name,
                            totalAmount: newAmount,
                            year: (int.parse(currYear) + 1).toString(),
                            startYear: (int.parse(startYear)).toString(),
                            endYear: (int.parse(startYear) + 1).toString(),
                          ));
                        } else {
                          _list.removeWhere((item) => item.rCode == user.rCode);
                        }

                        _cdblBulkModel = CdblBulkModel(cdblBulkReceive: _list);
                        AppConstants.sharedPreference.write(
                            'bulkBody', cdblBulkModelToMap(_cdblBulkModel));
                        widget.textEditingController.text = newAmount;
                      });
                    },
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

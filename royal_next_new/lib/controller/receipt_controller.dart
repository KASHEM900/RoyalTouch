import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:royal_next_app/model/receipt_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class ReceiptController extends GetxController {
  var isLoading = true.obs;
  var clientReceipt = <ReceiptModel>[].obs;

  var formDate = DateFormat('MM/dd/yyyy')
      .format(DateTime(DateTime.now().year, DateTime.now().month, 1))
      .obs;
  var toDate = DateFormat('MM/dd/yyyy').format(DateTime.now()).obs;

  void setFromDate(value) => formDate.value = value;

  void setToDate(value) => toDate.value = value;

  String todayDate() {
    final DateFormat formatter = DateFormat('MM/dd/yyyy');
    final String formatted = formatter.format(DateTime.now());
    return formatted;
  }

  List<ReceiptModel> get receipt {
    return clientReceipt;
  }

  void getReceipt() async {
    try {
      isLoading(true);
      var receipt = await RemoteService.fetchReceipt(formDate, toDate);
      clientReceipt.assignAll(receipt!);
        } finally {
      isLoading(false);
    }
  }
}

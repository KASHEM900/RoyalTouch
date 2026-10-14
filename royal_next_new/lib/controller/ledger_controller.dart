import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:royal_next_app/model/ledger_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class LedgerController extends GetxController {
  var isLoading = true.obs;
  var clientLedger = LedgerModel(
      accHolderName: '',
      fathersName: '',
      mothersName: '',
      accNo: '',
      boId: '',
      address: '',
      ledgerMains: []).obs;

  var fromDate = DateFormat('MM/dd/yyyy')
      .format(DateTime(DateTime.now().year, DateTime.now().month, 1))
      .obs;
  var toDate = DateFormat('MM/dd/yyyy').format(DateTime.now()).obs;

  void setFromDate(value) =>
      fromDate.value = DateFormat('MM/dd/yyyy').format(value);

  void setToDate(value) =>
      toDate.value = DateFormat('MM/dd/yyyy').format(value);

  RxString getFromDate() {
    return fromDate;
  }

  RxString getToDate() {
    return toDate;
  }

  String todayDate() {
    final DateFormat formatter = DateFormat('MM/dd/yyyy');
    final String formatted = formatter.format(DateTime.now());
    return formatted;
  }

  @override
  void onInit() {
    fetchClientLedger();
    super.onInit();
  }

  LedgerModel get ledgerInfo {
    return clientLedger.value;
  }

  void fetchClientLedger() async {
    try {
      isLoading(true);
      var ledger = await RemoteService.fetchClientLedger(fromDate, toDate);
      if (ledger != null) {
        clientLedger.value = ledger;
      }
    } catch (error) {
      //print("Ledger Error: $error");
    } finally {
      isLoading(false);
    }
  }
}

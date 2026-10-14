import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:royal_next_app/model/confirmation_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class ConfirmationController extends GetxController {
  var isLoading = true.obs;
  var confirmationData = ConfirmationModel(ledgerBalBeforeTrading: '', receipt: '', payment: '', netAmtOfTrading: '', colsingBalOfDay: '', confirmationMains: []).obs;

  var date = DateFormat('MM/dd/yyyy').format(DateTime.now()).obs;

  void setDate(value) => date.value = value;

  ConfirmationModel get confirmation {
    return confirmationData.value;
  }

  void fetchConfirmationInfo() async {
    try {
      isLoading(true);
      var info = await RemoteService.fetchConfirmationInfo(date);
      confirmationData.value = info!;
        } finally {
      isLoading(false);
    }
  }
}

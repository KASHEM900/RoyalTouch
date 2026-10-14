import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:royal_next_app/model/detail_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class PortfolioDetailsController extends GetxController {
  var isLoading = true.obs;
  var portfolioDetail = DetailModel(
      accHolderName: '',
      fathersName: '',
      mothersName: '',
      accNo: '',
      boId: '',
      address: '',
      jointHolder: '',
      openingShareBal: '',
      ledgerBal: '',
      portfolioValueMarketPrice: '',
      portfolioValueCostPric: '',
      deposit: '',
      withdrawnAmount: '',
      charges: '',
      netDeposit: '',
      realisedCapitalGainLoss: '',
      portfolioDetailsMains: [],
      portfolioDetailsIpo: [],
      portfolioDetailsBonus: [],
      portfolioDetailsRight: []).obs;

  DetailModel get detail {
    return portfolioDetail.value;
  }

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

  void fetchPortfolioDetail() async {
    try {
      isLoading(true);
      var details = await RemoteService.fetchDetail(fromDate, toDate);
      if (details != null) {
        portfolioDetail.value = details;
      }
    } finally {
      isLoading(false);
    }
  }
}

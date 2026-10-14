import 'package:get/get.dart';
import 'package:royal_next_app/model/portfolio_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class PortfolioController extends GetxController {
  var isLoading = true.obs;
  var portfolioData = PortfolioModel(
          accHolderName: '',
          fathersName: '',
          mothersName: '',
          accNo: '',
          boId: '',
          address: '',
          portfolioMains: [],
          portfolioPendingIpoApps: [],
          totalBuyCost: '',
          marketValue: '',
          maturedBalance: '',
          equity: '',
          saleReceivable: null,
          ledgerBalance: '',
          realisedGainLoss: '',
          accredCharges: '',
          unRealisedCapitalGainLoss: '',
          chargesAndFees: '',
          totalCapitalGainLoss: '',
          marginableSubTotal: SubTotal(
              subTotalCost: 0, subMarketValue: 0, subRealisedGainLoss: 0),
          nonMarginableSubTotal: SubTotal(
              subTotalCost: 0, subMarketValue: 0, subRealisedGainLoss: 0),
          grandSubTotal: SubTotal(
              subTotalCost: 0, subMarketValue: 0, subRealisedGainLoss: 0))
      .obs;

  @override
  void onInit() {
    fetchPortfolioData();
    super.onInit();
  }

  PortfolioModel get portfolio {
    // print("getting data");
    return portfolioData.value;
  }

  void fetchPortfolioData() async {
    try {
      isLoading(true);
      var portfolio = await RemoteService.fetchPortfolioData();
      //print("Prot Cont");
      if (portfolio != null) {
        portfolioData.value = portfolio;
      }
    } finally {
      isLoading(false);
    }
  }
}

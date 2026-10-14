import 'package:get/get.dart';
import 'package:royal_next_app/model/portfolio_live_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class PortfolioLiveController extends GetxController {
  var isLoading = true.obs;
  var portfolioData = PortfolioLiveModel(
          portfolioMains: [],
          totalBuyCost: '',
          marketValue: '',
          maturedBalance: '',
          equity: '',
          saleReceivable: '',
          ledgerBalance: '',
          realisedGainLoss: '',
          accredCharges: '',
          unRealisedCapitalGainLoss: '',
          chargesAndFees: '',
          totalCapitalGainLoss: '',
          marginableSubTotal: SubTotalLive(
              subTotalCost: 0, subMarketValue: 0, subRealisedGainLoss: 0),
          nonMarginableSubTotal: SubTotalLive(
              subTotalCost: 0, subMarketValue: 0, subRealisedGainLoss: 0),
          grandSubTotal: SubTotalLive(
              subTotalCost: 0, subMarketValue: 0, subRealisedGainLoss: 0))
      .obs;

  PortfolioLiveModel get portfolio {
    return portfolioData.value;
  }

  @override
  void onInit() {
    fetchPortfolioLiveData();
    super.onInit();
  }

  fetchPortfolioLiveData() async {
    try {
      isLoading(true);
      var portfolio = await RemoteService.fetchPortfolioLiveData();
      if (portfolio != null) {
        portfolioData.value = portfolio;
      }
    } finally {
      isLoading(false);
    }
  }
}

import 'package:get/get.dart';
import 'package:royal_next_app/model/itemByCodeModel.dart';
import 'package:royal_next_app/model/market_model.dart';
import 'package:royal_next_app/model/market_volume_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class MarketStatController extends GetxController {
  var isLoading = true.obs;
  var indexList = <IndexModel>[].obs;

  var volumeModel = MarketVolumeModel(
          trD_SNO: '',
          trD_TOTAL_TRADES: '',
          trD_TOTAL_VOLUME: '',
          trD_LM_DATE_TIME: '',
          trD_TOTAL_VALUE: '')
      .obs;

  var itemsHotList = <ItemByCodeModel>[].obs;

  var itemsLoseList = <ItemByCodeModel>[].obs;

  List<ItemByCodeModel> get itemsHotInfo {
    return itemsHotList;
  }

  List<ItemByCodeModel> get itemsLoseInfo {
    return itemsLoseList;
  }
  /* @override
  void onInit() {
    fetchPaymentInfo();
    super.onInit();
  }*/

  List<IndexModel> get indexInfo {
    return indexList;
  }

  MarketVolumeModel get volumeInfo {
    return volumeModel.value;
  }

  void fetchIndexInfo() async {
    try {
      isLoading(true);
      var indexes = await RemoteService.fetchIndexDetail();
      if (indexes != null) {
        indexList.assignAll(indexes);
      }
    } finally {
      isLoading(false);
    }
  }

  void fetchMarketVolumeInfo() async {
    try {
      isLoading(true);
      var volume = await RemoteService.fetchMarketVolume();
      if (volume != null) {
        volumeModel.value = volume;
      }
    } finally {
      isLoading(false);
    }
  }

  void fetchAllHotItemsInfo() async {
    try {
      isLoading(true);
      var items = await RemoteService.fetchAllHotItems();
      if (items != null) {
        itemsHotList.assignAll(items);
      }
    } finally {
      isLoading(false);
    }
  }

  void fetchAllLoseItemsInfo() async {
    try {
      isLoading(true);
      var items = await RemoteService.fetchAllLoseItems();
      if (items != null) {
        itemsLoseList.assignAll(items);
      }
    } finally {
      isLoading(false);
    }
  }
}

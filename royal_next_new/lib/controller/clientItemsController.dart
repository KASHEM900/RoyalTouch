import 'package:get/get.dart';
import 'package:royal_next_app/model/itemByCodeModel.dart';
import 'package:royal_next_app/model/market_model.dart';
import 'package:royal_next_app/model/market_volume_model.dart';
import 'package:royal_next_app/network/remote_service.dart';

class ClientItemsController extends GetxController {
  var isLoading = true.obs;

  var itemsByCodeList = <ItemByCodeModel>[].obs;

  /* @override
  void onInit() {
    fetchPaymentInfo();
    super.onInit();
  }*/

  List<ItemByCodeModel> get itemByCodeInfo {
    return itemsByCodeList;
  }

  void fetchItemsByCode() async {
    try {
      isLoading(true);
      var items = await RemoteService.fetchItemByCodes();
      if (items != null) {
        itemsByCodeList.assignAll(items);
      }
    } finally {
      isLoading(false);
    }
  }
}

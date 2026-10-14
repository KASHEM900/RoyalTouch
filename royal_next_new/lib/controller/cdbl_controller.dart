import 'package:get/get.dart';
import 'package:royal_next_app/model/cdbl_info.dart';
import 'package:royal_next_app/network/remote_service.dart';

class CdblController extends GetxController {
  var isLoading = true.obs;
  var cdblInfoList = CdblInfo(
          boId: '',
          boType: '',
          boCategory: '',
          firstHolderName: '',
          secondHolderName: '',
          thirdHolderName: '',
          contactPerson: '',
          sex: '',
          dob: '',
          regNo: '',
          fatherName: '',
          motherName: '',
          occupation: '',
          residency: '',
          country: '',
          address: '',
          city: '',
          division: '',
          postalCode: '',
          mobile: '',
          fax: '',
          email: '',
          statementCycleCode: '',
          nationality: '',
          comRegDate: '',
          bank: '',
          bankBranch: '',
          bankAc: '',
          routing: '',
          electronicDivident: '',
          passportNo: '',
          passportIssueDate: '',
          passportExpiryDate: '',
          passportIssuePlace: '',
          taxExemption: '',
          taxIdentficationNo: '',
          exchangeName: '',
          tradingId: '',
          aCode: '',
          oDate: '')
      .obs;

  /*@override
  void onInit() {
    fetchCdblInfo();
    super.onInit();
  }*/

  CdblInfo get info {
    return cdblInfoList.value;
  }

  void fetchCdblInfo() async {
    try {
      isLoading(true);
      var info = await RemoteService.fetchCdblInfo();
      cdblInfoList.value = info!;
    } finally {
      isLoading(false);
    }
  }
}

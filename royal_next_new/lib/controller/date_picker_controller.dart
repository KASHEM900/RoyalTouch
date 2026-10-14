import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DatePickerController extends GetxController {
  var startDate = DateFormat('MM/dd/yyyy')
      .format(DateTime(DateTime.now().year, DateTime.now().month, 1))
      .obs;
  var endDate = DateFormat('MM/dd/yyyy').format(DateTime.now()).obs;

  @override
  void onInit() {
    startDate.value = getPascalDate();
    super.onInit();
  }

  getPascalDate() {
    var pascalDate =
        DateFormat('MM/dd/yyyy').format(DateTime(DateTime.now().year, 7, 1));
    var currentDate = DateFormat('MM/dd/yyyy').format(DateTime.now());

    if (currentDate.compareTo(pascalDate) > 0) {
      return DateFormat('MM/dd/yyyy')
          .format(DateTime(DateTime.now().year, 7, 1));
    } else {
      return DateFormat('MM/dd/yyyy')
          .format(DateTime(DateTime.now().year - 1, 7, 1));
    }
  }

  void setFromDate(value) =>
      startDate.value = DateFormat('MM/dd/yyyy').format(value);

  void setToDate(value) =>
      endDate.value = DateFormat('MM/dd/yyyy').format(value);
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/cdbl_controller.dart';
import 'package:royal_next_app/controller/cdbl_payment_controller.dart';
import 'package:royal_next_app/shared/app_bar_custom_page.dart';
import 'package:royal_next_app/widget/cdbl_payment_item.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';

class CdblScreen extends StatelessWidget {
  final CdblController cdblController = Get.put(CdblController());
  final CdblPaymentController cdblPaymentController =
      Get.put(CdblPaymentController());

  CdblScreen({super.key});

  @override
  Widget build(BuildContext context) {
    cdblController.fetchCdblInfo();
    cdblPaymentController.fetchPaymentInfo();
    return Scaffold(
      body: DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBarCustomWidget(
              pageTitle: 'CDBL',
              bottomWidget: _buildTabBar(),
              height: 0,
            ),
            body: Container(
              child: TabBarView(children: [
                Card(
                  margin: EdgeInsets.zero,
                  elevation: 2,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(0.0),
                      topRight: Radius.circular(0.0),
                    ),
                  ),
                  child: _cdblInfoData(),
                ),
                Card(
                  margin: EdgeInsets.zero,
                  elevation: 2,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(0.0),
                      topRight: Radius.circular(0.0),
                    ),
                  ),
                  child: Obx(() {
                    if (cdblPaymentController.isLoading.value) {
                      return CustomCircularProgressIndicator(
                        logo: Image.asset('assets/logo/icon.png'),
                        strokeWidth: 4.0,
                        color1: Colors.blue,
                        color2: Colors.red,
                      );
                    } else {
                      return _cdblPaymentList(context);
                    }
                  }),
                ),
              ]),
            ),
          )),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
        /*indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: CustomColors.PrimaryColor),*/
        tabs: [
          Tab(
            child: Container(
              /*decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(50)),*/
              child: const Align(
                alignment: Alignment.center,
                child: Text(
                  "Info",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          Tab(
            child: Container(
              /*decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(50)),*/
              child: const Align(
                alignment: Alignment.center,
                child: Text(
                  "Payment reports",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ]);
  }

  Widget _cdblPaymentList(BuildContext context) {
    return ListView.separated(
      separatorBuilder: (context, index) => const Divider(
        color: Colors.grey,
      ),
      itemCount: cdblPaymentController.paymentList.length,
      itemBuilder: (context, index) =>
          CdblPaymentItem(cdblPaymentController.paymentList[index]),
    );
  }

  Widget _cdblInfoData() {
    return Container(
      child: Obx(() {
        if (cdblController.isLoading.value) {
          return  Center(
              child: CustomCircularProgressIndicator(
            logo: Image.asset('assets/logo/icon.png'),
            strokeWidth: 4.0,
            color1: Colors.blue,
            color2: Colors.red,
          ));
        } else {
          return ListView(
            children: [
              const SizedBox(
                height: 16,
              ),
              const Center(
                child: Text(
                  'PERSONAL DETAILS',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _dataPersonalInfo(),
              const SizedBox(
                height: 16,
              ),
              const Center(
                child: Text(
                  'SHORT NAME',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _dataShortName(),
              const SizedBox(
                height: 16,
              ),
              const Center(
                child: Text(
                  'PASSPORT DETAILS',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _dataPassportInfo(),
              const SizedBox(
                height: 16,
              ),
              const Center(
                child: Text(
                  'TAX DETAILS',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _dataTextDetails(),
              const SizedBox(
                height: 16,
              ),
              const Center(
                child: Text(
                  'EXCHANGE DETAILS',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _dataExchangeDetails(),
            ],
          );
        }
      }),
    );
  }

  Widget _dataPersonalInfo() {
    return DataTable(
      columnSpacing: 16,
      headingRowHeight: 8,
      dataRowHeight: double.parse('32'),
      columns: const [
        DataColumn(label: Text("")),
        DataColumn(label: Text("")),
      ],
      rows: [
        DataRow(cells: [
          const DataCell(Text('BO ID')),
          DataCell(Text(cdblController.info.boId)),
        ]),
        DataRow(cells: [
          const DataCell(Text('BO Type')),
          DataCell(Text(cdblController.info.boType)),
        ]),
        DataRow(cells: [
          const DataCell(Text('BO Category')),
          DataCell(Text(cdblController.info.boCategory)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Sex Code')),
          DataCell(Text(cdblController.info.sex)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Date of Birth')),
          DataCell(Text(AppConstants.formattedDate(cdblController.info.dob))),
        ]),
        DataRow(cells: [
          const DataCell(Text('Registration Number')),
          DataCell(Text(cdblController.info.regNo)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Father\'s Name')),
          DataCell(Text(cdblController.info.fatherName)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Mother\'s Name')),
          DataCell(Text(cdblController.info.motherName)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Citizenship')),
          DataCell(Text(cdblController.info.residency)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Address')),
          DataCell(Text(cdblController.info.address)),
        ]),
        DataRow(cells: [
          const DataCell(Text('City')),
          DataCell(Text(cdblController.info.city)),
        ]),
        DataRow(cells: [
          const DataCell(Text('State/Division')),
          DataCell(Text(cdblController.info.division)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Postal Code')),
          DataCell(Text(cdblController.info.postalCode)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Contact No')),
          DataCell(Text(cdblController.info.mobile)),
        ]),
        DataRow(cells: [
          const DataCell(Text('E-mail')),
          DataCell(Text(cdblController.info.email)),
        ]),
      ],
    );
  }

  Widget _dataShortName() {
    return DataTable(
      columnSpacing: 16,
      headingRowHeight: 8,
      dataRowHeight: double.parse('32'),
      columns: const [
        DataColumn(label: Text("")),
        DataColumn(label: Text("")),
      ],
      rows: [
        DataRow(cells: [
          const DataCell(Text('First Holder')),
          DataCell(Text(cdblController.info.firstHolderName)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Second Holder')),
          DataCell(Text(cdblController.info.secondHolderName)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Third Holder')),
          DataCell(Text(cdblController.info.thirdHolderName)),
        ]),
      ],
    );
  }

  Widget _dataPassportInfo() {
    return DataTable(
      columnSpacing: 16,
      headingRowHeight: 8,
      dataRowHeight: double.parse('32'),
      columns: const [
        DataColumn(label: Text("")),
        DataColumn(label: Text("")),
      ],
      rows: [
        DataRow(cells: [
          const DataCell(Text('Passport No')),
          DataCell(Text(cdblController.info.passportNo)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Passport Expiry Date')),
          DataCell(Text(cdblController.info.passportExpiryDate)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Routing Number')),
          DataCell(Text(cdblController.info.routing)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Bank Name')),
          DataCell(Text(cdblController.info.bank)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Branch Name')),
          DataCell(Text(cdblController.info.bankBranch)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Bank A/C No.')),
          DataCell(Text(cdblController.info.bankAc)),
        ]),
      ],
    );
  }

  Widget _dataTextDetails() {
    return DataTable(
      columnSpacing: 16,
      headingRowHeight: 8,
      dataRowHeight: double.parse('32'),
      columns: const [
        DataColumn(label: Text("")),
        DataColumn(label: Text("")),
      ],
      rows: [
        DataRow(cells: [
          const DataCell(Text('Tax Exemption')),
          DataCell(Text(cdblController.info.taxExemption)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Tax Identification No')),
          DataCell(Text(cdblController.info.taxIdentficationNo)),
        ]),
      ],
    );
  }

  Widget _dataExchangeDetails() {
    return DataTable(
      columnSpacing: 16,
      headingRowHeight: 8,
      dataRowHeight: double.parse('32'),
      columns: const [
        DataColumn(label: Text("")),
        DataColumn(label: Text("")),
      ],
      rows: [
        DataRow(cells: [
          const DataCell(Text('Exchange Name')),
          DataCell(Text(cdblController.info.exchangeName)),
        ]),
        DataRow(cells: [
          const DataCell(Text('Trading Id')),
          DataCell(Text(cdblController.info.tradingId)),
        ]),
      ],
    );
  }
}

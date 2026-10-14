import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/constants/payment_enum.dart';
import 'package:royal_next_app/controller/cdbl_controller.dart';
import 'package:royal_next_app/controller/cdbl_payment_controller.dart';
import 'package:royal_next_app/controller/eft_status_controller.dart';
import 'package:royal_next_app/helper/CustomColors.dart';
import 'package:royal_next_app/model/eft_status_model.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/shared/paymenr_page.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/util.dart';
import 'package:royal_next_app/widget/checkbox_list_view.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:uuid/uuid.dart';

class Wallet1 extends StatefulWidget {
  const Wallet1({
    super.key,
    required this.navigatorKey,
    required this.filter,
  });
  final GlobalKey<NavigatorState> navigatorKey;
  final WalletSection filter;
  @override
  State<Wallet1> createState() => _WalletState();
}

class _WalletState extends State<Wallet1> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  //var isLoading = true.obs;

  @override
  Widget build(BuildContext context) {
    clear();
    return StreamBuilder<Object>(
      stream: context
          .read<AppState>()
          .timedItem(TabItem.Wallet, const Duration(milliseconds: 200), 15),
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          if (widget.filter == WalletSection.OnlineDeposite) {
            _listItems.add(_onlineDeposite());
            _listKey.currentState?.insertItem(_listItems.length - 1);
          }
          if (widget.filter == WalletSection.Withdraw) {
            //_listItems.add(_eftStatusContent(eftStatusController));
            _listKey.currentState?.insertItem(_listItems.length - 1);
          }
          if (widget.filter == WalletSection.BulkWithdraw) {
            //_listItems.add(_ledgerView());
            _listKey.currentState?.insertItem(_listItems.length - 1);
          }
          if (widget.filter == WalletSection.RequisitionsStatus) {
            //_listItems.add(_cdblInfoData());
            _listKey.currentState?.insertItem(_listItems.length - 1);
          }
        }
        return _listItems.isEmpty
            ? SliverToBoxAdapter(
                child: Center(
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: CustomCircularProgressIndicator(
                      logo: Image.asset('assets/logo/icon.png'),
                      strokeWidth: 4.0,
                      color1: Colors.blue,
                      color2: Colors.red,
                    ),
                  ),
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.only(
                  bottom: 16,
                  left: 16,
                  right: 16,
                ),
                sliver: SliverAnimatedList(
                  key: _listKey,
                  initialItemCount: _listItems.length,
                  itemBuilder: (context, index, animation) {
                    return FadeTransition(
                      opacity: CurvedAnimation(
                        curve: Curves.easeIn,
                        parent: animation,
                      ).drive((Tween<double>(
                        begin: 0.0,
                        end: 1.0,
                      ))),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: _listItems[index],
                      ),
                    );
                  },
                ),
              );
      },
    );
  }

  void clear() {
    if (_listKey.currentState != null) {
      for (int i = 0; i < _listItems.length; i++) {
        _listKey.currentState!.removeItem(
          0,
          (context, animation) => Container(),
          duration: const Duration(milliseconds: 300),
        );
      }
    }
    _listItems.clear();
  }

  late String amount;
  final GlobalKey<FormState> _formKeyCdbl = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKeyDeposit = GlobalKey<FormState>();
  late final PaymentEnum paymentEnum = PaymentEnum.onlineDeposit;

  CdblPaymentController _controller = CdblPaymentController();
  final EftStatusController eftStatusController =
      Get.put(EftStatusController());

  final CdblController cdblController = Get.put(CdblController());
  var isLoading = false;
  @override
  void didChangeDependencies() {
    _controller = Get.put(CdblPaymentController());
    super.didChangeDependencies();
  }

  Widget _onlineDeposite() {
    TextEditingController editingController = TextEditingController();
    return Scaffold(
      appBar: AppBar(
        shape: const ContinuousRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(50),
            bottomRight: Radius.circular(50),
          ),
        ),
        backgroundColor: Colors.transparent,
        toolbarHeight: MediaQuery.of(context).size.height * 0.12,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              paymentEnum == PaymentEnum.cdblPayment
                  ? "Pay CDBL"
                  : "Online Deposit",
              style: TextStyle(
                fontSize: 24,
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        leading: Container(
          margin: const EdgeInsets.only(top: 32.0, left: 16.0),
          child: MaterialButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            color: Theme.of(context).iconTheme.color,
            textColor: Theme.of(context).scaffoldBackgroundColor,
            padding: const EdgeInsets.all(8),
            shape: const CircleBorder(),
            child: const Icon(
              Icons.arrow_back,
              size: 24,
            ),
          ),
        ),
        excludeHeaderSemantics: false,
        automaticallyImplyLeading: true,
      ),
      body: Container(
        child: Center(
          child: paymentEnum == PaymentEnum.cdblPayment
              ? Builder(builder: (context) {
                  // Check loading state without using Obx
                  final isLoading = _controller.isCdblBulkLoading.value;

                  if (isLoading) {
                    return Center(
                        child: CustomCircularProgressIndicator(
                      logo: Image.asset('assets/logo/icon.png'),
                      strokeWidth: 4.0,
                      color1: Colors.blue,
                      color2: Colors.red,
                    ));
                  } else {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        CheckBoxInListView(editingController),
                        const SizedBox(height: 16),
                        _cdblPaymentInputField(editingController),
                        const SizedBox(height: 16),
                        _submitButton(editingController),
                      ],
                    );
                  }
                })
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Deposit"),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _depositInputField() {
    return Padding(
      padding: const EdgeInsets.only(left: 25, right: 25),
      child: Form(
        key: _formKeyDeposit,
        child: TextFormField(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Deposit amount can't be empty";
            } else if (int.tryParse(value) == null || int.parse(value) < 10) {
              return "Minimum Deposit amount is BDT 10";
            }
            return null;
          },
          onChanged: (value) {
            setState(() {
              amount = value;
            });
          },
          decoration: const InputDecoration(
            contentPadding:
                EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(25)),
            ),
            hintText: 'Deposit amount',
            prefixText: "৳ ",
            hintStyle: TextStyle(color: CustomColors.TextColor),
          ),
        ),
      ),
    );
  }

  Widget _cdblPaymentInputField(TextEditingController editingController) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: Form(
        key: _formKeyCdbl,
        child: TextFormField(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: TextInputType.number,
          controller: editingController,
          readOnly: true,
          validator: (value) {
            if (value == null || value.isEmpty || int.parse(value) < 10) {
              return 'Please select an account';
            }
            return null;
          },
          onChanged: (value) {
            setState(() {
              amount = value;
              //print(amount);
            });
          },
          decoration: const InputDecoration(
            contentPadding:
                EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(25)),
            ),
            hintText: 'Deposit amount',
            prefixText: "৳ ",
            hintStyle: TextStyle(color: CustomColors.TextColor),
          ),
        ),
      ),
    );
  }

  Widget _submitButton(TextEditingController editingController) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        Container(
          height: 1.2 * (MediaQuery.of(context).size.height / 20),
          width: 7 * (MediaQuery.of(context).size.width / 10),
          margin: const EdgeInsets.only(bottom: 8),
          child: Builder(
            builder: (context) => ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 4.0,
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
              ),
              onPressed: () async {
                if (paymentEnum == PaymentEnum.cdblPayment) {
                  if (_formKeyCdbl.currentState!.validate()) {
                    _controller.applyCdblBulkReceive(editingController.text);
                  }
                } else {
                  setState(() {
                    isLoading = true;
                  });
                  if (_formKeyDeposit.currentState!.validate()) {
                    var ip = await MyUtil().getPublicIP();
                    // Fallback: navigate to WebView for online deposit
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WebView(
                          amount: amount,
                          paymentEnum: PaymentEnum.onlineDeposit,
                          title: "Online Deposit",
                          ip: ip!,
                          transactionId: const Uuid().v1(),
                        ),
                      ),
                    );
                  }
                  setState(() {
                    isLoading = false;
                  });
                }
              },
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Submit",
                      style: TextStyle(
                        color: Colors.white,
                        letterSpacing: 1.5,
                        fontSize: 18,
                      ),
                    ),
            ),
          ),
        )
      ],
    );
  }

/////////////   Start Reqisation Sattus //////////////////

  Widget _eftStatusContent(EftStatusController eftStatusController) {
    return Container(
      child: GetBuilder<EftStatusController>(
        init: eftStatusController,
        builder: (controller) {
          if (controller.isLoading.value) {
            return Center(
                child: CustomCircularProgressIndicator(
              logo: Image.asset('assets/logo/icon.png'),
              strokeWidth: 4.0,
              color1: Colors.blue,
              color2: Colors.red,
            ));
          } else {
            //print("EFT");
            return Container(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Requisition Submitted From SMS or Web or App or Branch',
                      style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  controller.status.eftSumittedRequisitions != null
                      ? _buildStatusFirstTable(controller)
                      : Container(
                          child: const Text("No data found."),
                        ),
                  const SizedBox(height: 8.0),
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Only Approved Requisitions',
                      style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  controller.status.eftApprovedRequisitions != null
                      ? _buildStatusSecondTable(controller)
                      : Container(child: const Text("No data found.")),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildStatusFirstTable(EftStatusController eftStatusController) {
    List<EftSumittedRequisition> list =
        eftStatusController.status.eftSumittedRequisitions;
    /*list.add(new EftSumittedRequisition(
        date: '02-Mar-2021',
        status: 'Received...',
        amount: '50,000.00',
        code: '35261',
        deleted: 'No',
        registered: 'Yes',
        eftSumittedRequisitionIf: 'No'));*/

    return Expanded(
      child: ListView(
        scrollDirection: Axis.vertical,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
                columnSpacing: 36.0,
                headingRowColor: MaterialStateColor.resolveWith(
                    (states) => CustomColors.TableHeaderColor),
                dataRowHeight: double.parse('32'),
                columns: const [
                  DataColumn(label: Text("Date")),
                  DataColumn(label: Text("Code")),
                  DataColumn(label: Text("Amount")),
                  DataColumn(label: Text("Status")),
                  DataColumn(label: Text("Registered")),
                  DataColumn(label: Text("Deleted")),
                  DataColumn(label: Text("I/F")),
                ],
                rows: list
                    .map(
                      (e) => DataRow(cells: [
                        DataCell(
                          Text(e.date),
                        ),
                        DataCell(
                          Text(e.code),
                        ),
                        DataCell(
                          Text(e.amount),
                        ),
                        DataCell(
                          Text(e.status),
                        ),
                        DataCell(
                          Text(e.registered),
                        ),
                        DataCell(
                          Text(e.deleted),
                        ),
                        DataCell(
                          Text(e.eftSumittedRequisitionIf),
                        ),
                      ]),
                    )
                    .toList()),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSecondTable(EftStatusController eftStatusController) {
    List<EftApprovedRequisition> list =
        eftStatusController.status.eftApprovedRequisitions;
    /*list.add(new EftApprovedRequisition(
        date: '02-Mar-2021',
        status: 'Received...',
        amount: '50,000.00',
        code: '35261'));*/

    return Expanded(
      child: ListView(
        scrollDirection: Axis.vertical,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
                columnSpacing: 40.0,
                headingRowColor: MaterialStateColor.resolveWith(
                    (states) => CustomColors.TableHeaderColor),
                dataRowHeight: double.parse('32'),
                columns: const [
                  DataColumn(label: Text("Date")),
                  DataColumn(label: Text("Code")),
                  DataColumn(label: Text("Amount")),
                  DataColumn(label: Text("Status")),
                ],
                rows: list
                    .map(
                      (e) => DataRow(cells: [
                        DataCell(
                          Text(e.date),
                        ),
                        DataCell(
                          Text(e.code),
                        ),
                        DataCell(
                          Text(e.amount),
                        ),
                        DataCell(
                          Text(e.status),
                        ),
                      ]),
                    )
                    .toList()),
          ),
        ],
      ),
    );
  }

////////////////   End Reqisation Sattus //////////////////
}

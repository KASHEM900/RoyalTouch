import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/IpoController.dart';
import 'package:royal_next_app/controller/cdbl_controller.dart';
import 'package:royal_next_app/controller/cdbl_payment_controller.dart';
import 'package:royal_next_app/model/applied_ipo_model.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/ipo_detail_bulk_screen.dart';
import 'package:royal_next_app/widgets/items/ipo_detail_screen.dart';
import 'package:royal_next_app/widgets/items/update_address.dart';
import 'package:royal_next_app/widgets/items/update_bank.dart';
import 'package:royal_next_app/widgets/items/update_eTIN.dart';
import 'package:royal_next_app/widgets/items/update_email.dart';
import 'package:royal_next_app/widgets/items/update_mobile.dart';
import 'package:royal_next_app/widgets/items/update_nominee.dart';

// ignore: must_be_immutable
class Service extends StatefulWidget {
  Service({
    super.key,
    required this.navigatorKey,
    required this.filter,
  });

  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  final ServiceSection filter;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<Service> createState() => _ServiceState();
}

class _ServiceState extends State<Service> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  final IpoController _ipoController = Get.put(IpoController());

  @override
  Widget build(BuildContext context) {
    clear();
    if (widget.filter == ServiceSection.AddressUpdate) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: AddressUpdate(),
        ),
      );
    }
    if (widget.filter == ServiceSection.BankUpdate) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: UpdateBank(),
        ),
      );
    }
    if (widget.filter == ServiceSection.MobileUpdate) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: UpdateMobile(),
        ),
      );
    }
    if (widget.filter == ServiceSection.EmailUpdate) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: UpdateEmail(),
        ),
      );
    }
    if (widget.filter == ServiceSection.ETINUpdate) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: UpdateETIN(),
        ),
      );
    }
    if (widget.filter == ServiceSection.NomineeUpdate) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: UpdateNominee(),
        ),
      );
    }
    if (widget.filter == ServiceSection.ApplyIPO ||
        widget.filter == ServiceSection.ApplyBulkIPO) {
      return SliverToBoxAdapter(
        child: Obx(() {
          if (_ipoController.isIpoListLoading.value) {
            return _ipoLoadingIndicator();
          }
          if (_ipoController.ipoList.isEmpty) {
            return _noIpoData(context);
          }
          return widget.filter == ServiceSection.ApplyIPO
              ? _ipoApply(_ipoController)
              : _ipoBulkApply(_ipoController);
        }),
      );
    }

    return StreamBuilder<Object>(
        stream: context
            .read<AppState>()
            .timedItem(TabItem.Service, const Duration(milliseconds: 200), 15),
        builder: (context, snapshot) {
          if (snapshot.data != null) {
            //var article =
            //Article.fromJson(snapshot.data! as Map<String, dynamic>);

            if (widget.filter == ServiceSection.IPOGenie) {
              _listItems.add(_ipoGenie());
              //_listKey.currentState?.insertItem(_listItems.length - 1);
            }

            /*if (widget.filter == ServiceSection.AppliedIPO) {
              _ipoController.fetchAppliedIpo();

              if (_ipoController.appliedIpoList.isNotEmpty) {
                _listItems.add(_appliedIpo());
              }
            }*/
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
              : SliverAnimatedList(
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
                      child: _listItems[index],
                    );
                  },
                );
        });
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

  Widget _ipoLoadingIndicator() {
    return Center(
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
    );
  }

  Widget _noIpoData(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final foreground =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
    final muted = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primary.withValues(alpha: 0.14)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.05),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                size: 34,
                color: primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No IPO data found',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: foreground,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'IPO details will be available soon.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: muted,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  var isLoading = true.obs;

  final CdblPaymentController cdblPaymentController =
      Get.put(CdblPaymentController());

  final CdblController cdblController = Get.put(CdblController());

  // IPO Apply

  Widget _ipoApply(IpoController ipoController) {
    return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 5,
              blurRadius: 7,
              offset: const Offset(0, 3), // changes position of shadow
            ),
          ],
        ),
        child: SingleChildScrollView(
          //height: 500,
          scrollDirection: Axis.vertical,
          child: Wrap(
            children: [
              Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 32.0, bottom: 32.0),
                    child: Text(
                      'Select an IPO',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black, // Text color
                      ),
                    ),
                  ),
                  const Divider(height: 0, thickness: 1.0),
                  const SizedBox(
                    height: 16,
                  ),
                  ListView.builder(
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    itemCount: ipoController.ipoList.length,
                    itemBuilder: (BuildContext context, int index) {
                      final user = ipoController.ipoList[index];
                      return Card(
                        color: Colors.teal[100],
                        shadowColor: Colors.teal[50],
                        child: ListTile(
                          onTap: () => {
                            Get.to(
                              () => IpoDetailsScreen(name: user.ipoName),
                            )

                            // Navigator.push(context,MaterialPageRoute( builder: (context) =>
                            //            IpoDetailsScreen(name: user.ipoName)),
                            // ),
                          },
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xff764abc),
                            child: Text(user.sl),
                          ),
                          title: Text(
                            " ${user.ipoName}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          trailing: const Icon(Icons.arrow_circle_right),
                        ),
                      );
                    },
                    //separatorBuilder: (BuildContext context, int index) =>
                    // SizedBox(
                    //height: 10,
                    //),
                  ),
                ],
              ),
            ],
          ),
        ));
  }

  // Bulk IPO Apply

  Widget _ipoBulkApply(IpoController ipoController) {
    return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 5,
              blurRadius: 7,
              offset: const Offset(0, 3), // changes position of shadow
            ),
          ],
        ),
        child: SingleChildScrollView(
          //height: 500,
          scrollDirection: Axis.vertical,
          child: Wrap(
            children: [
              Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0, bottom: 16.0),
                    child: Text(
                      'Select an IPO',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black, // Text color
                      ),
                    ),
                  ),
                  const Divider(height: 0, thickness: 1.0),
                  const SizedBox(
                    height: 7,
                  ),
                  ListView.builder(
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    itemCount: ipoController.ipoList.length,
                    itemBuilder: (BuildContext context, int index) {
                      final user = ipoController.ipoList[index];
                      return Card(
                        color: Colors.teal[100],
                        shadowColor: Colors.teal[50],
                        child: ListTile(
                          onTap: () => {
                            Get.to(() => IpoDetailsScreen(name: user.ipoName))

                            // Navigator.push(context, MaterialPageRoute( builder: (context) =>
                            //           IpoDetailsBulkScreen(name: user.ipoName)),
                            // ),
                          },
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xff764abc),
                            child: Text(user.sl),
                          ),
                          title: Text(
                            " ${user.ipoName}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          trailing: const Icon(Icons.arrow_circle_right),
                        ),
                      );
                    },
                    //separatorBuilder: (BuildContext context, int index) =>
                    // SizedBox(
                    //height: 10,
                    //),
                  ),
                ],
              ),
            ],
          ),
        ));
  }

  //IPO Genie
  Widget _ipoGenie() {
    _ipoController.fetchIpoGenieStatus();

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            Image.asset(
              'assets/images/IPOGenieLogo.png',
              height: 150,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    'This section contains the Terms of Use of the Royal "IPO Genie": '
                    'By availing this service you are agreeing to these Terms.',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '1. Under this service you hereby give consent to Royal Capital Ltd. '
                    '(RCL) to apply all the forthcoming IPO (except Mutual Funds and '
                    'which RCL think fit not to apply) on your behalf.',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '2. You will keep sufficient balance in your account to avail this service. '
                    'If your account dose not have sufficient balance then you can not '
                    'held responsible RCL for not applying any IPO (S).',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '3. RCL reserves the right to delete, modify, change or discontinue '
                    'this service without giving notice to any user, individual, '
                    'group of individuals and institutions.',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() {
                    if (_ipoController.isLoading.value) {
                      return const LinearProgressIndicator();
                    } else {
                      return Container(
                        child: (_ipoController.genieStatus.activeStatus ||
                                _ipoController.isGenieSuccess.value)
                            ? Text(
                                'This Service is Already Active For Your Code '
                                '${AppConstants.sharedPreference.read("aCode")}'
                                'To deactivate this service, please contact with nearest branch or call at: 09606016379',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : Column(
                                children: [
                                  Text(
                                    'Register Service for your code ${AppConstants.sharedPreference.read("aCode")}',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ButtonTheme(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        elevation: 4.0,
                                        backgroundColor: Colors.teal[200],
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(30.0),
                                        ),
                                      ),
                                      onPressed: () {
                                        showAlertDialog(context);
                                      },
                                      child: const Text(
                                        "Register Now",
                                        style: TextStyle(
                                          color: Colors.white,
                                          letterSpacing: 1.5,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      );
                    }
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Applied Ipo LIst

  /*Widget _appliedIpo() {
    print("INNER IPO");
    _ipoController.fetchAppliedIpo();
    //RemoteService.fetchAppliedIpo();
    final List<AppliedIpoModel> ipoList = _ipoController.appliedIpoInfo;

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 36.0,
          headingRowColor: MaterialStateColor.resolveWith(
              (states) => Colors.teal[200] ?? Colors.teal),
          dataRowMinHeight: double.parse('32'),
          columns: const [
            DataColumn(label: Text("SL")),
            DataColumn(label: Text("Apply Date")),
            DataColumn(label: Text("IPO Name")),
            DataColumn(label: Text("MR No")),
            DataColumn(label: Text("AC Type")),
            DataColumn(label: Text("RCV Type")),
            DataColumn(label: Text("Applied Status")),
            DataColumn(label: Text("IPO Result")),
          ],
          rows: ipoList
              .map(
                (e) => DataRow(cells: [
                  DataCell(
                    Text(e.sl ?? ''),
                  ),
                  DataCell(
                    Text(e.applyDate ?? ''),
                  ),
                  DataCell(
                    Text(e.ipoName ?? ''),
                  ),
                  DataCell(
                    Text(e.mrNo ?? ''),
                  ),
                  DataCell(
                    Text(e.acType ?? ''),
                  ),
                  DataCell(
                    Text(e.rcvType ?? ''),
                  ),
                  DataCell(
                    Text(e.appliedStatus ?? ''),
                  ),
                  DataCell(
                    Text(e.ipoResult ?? ''),
                  ),
                ]),
              )
              .toList(),
        ),
      ),
    );
  }*/

  showAlertDialog(BuildContext context) {
    // set up the buttons
    Widget cancelButton = TextButton(
      child: const Text("Cancel"),
      onPressed: () {
        Navigator.pop(context);
      },
    );
    Widget continueButton = TextButton(
      child: const Text("Confirm"),
      onPressed: () {
        _ipoController.applyIpoGenie();
        Navigator.pop(context);
      },
    );
    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text(
        "Confirmation!",
        style: TextStyle(
            color: Theme.of(context).colorScheme.secondary,
            fontWeight: FontWeight.bold),
      ),
      content: const Text("Do you want to register for IPO Genie?"),
      actions: [
        cancelButton,
        continueButton,
      ],
    );
    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }
}

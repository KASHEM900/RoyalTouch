import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/confirmation_controller.dart';
import 'package:royal_next_app/controller/date_picker_controller.dart';
import 'package:royal_next_app/controller/ledger_controller.dart';
import 'package:royal_next_app/controller/portfolio_controller.dart';
import 'package:royal_next_app/controller/portfolio_details_controller.dart';
import 'package:royal_next_app/controller/portfolio_live_controller.dart';
import 'package:royal_next_app/controller/receipt_controller.dart';
import 'package:royal_next_app/helper/CustomColors.dart';
import 'package:royal_next_app/model/confirmation_model.dart';
import 'package:royal_next_app/model/detail_model.dart';
import 'package:royal_next_app/model/ledger_model.dart';
import 'package:royal_next_app/model/portfolio_live_model.dart'
    as PortfolioLive;
import 'package:royal_next_app/model/portfolio_model.dart' as Portfolio;
import 'package:royal_next_app/model/portfolio_model.dart';
import 'package:royal_next_app/model/receipt_model.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class Reports extends StatefulWidget {
  const Reports({
    super.key,
    required this.navigatorKey,
    required this.filter,
  });
  final GlobalKey<NavigatorState> navigatorKey;
  final ReportsSection filter;

  @override
  State<Reports> createState() => _ReportsState();
}

class _ReportsState extends State<Reports> {
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  var isLoading = true.obs;
  bool isLoading1 = false;
  //Report Page Model All Start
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
          realisedGainLoss: null,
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

  final DatePickerController datePickerController =
      Get.put(DatePickerController());

  final LedgerController ledgerController = Get.put(LedgerController());

  final ConfirmationController confirmationController =
      Get.put(ConfirmationController());

  final ReceiptController receiptController = Get.put(ReceiptController());

  final PortfolioDetailsController portfolioDetailsController =
      Get.put(PortfolioDetailsController());

  final PortfolioController portfolioController =
      Get.put(PortfolioController());

  final PortfolioLiveController portfolioLiveController =
      Get.put(PortfolioLiveController());

  @override
  void initState() {
    super.initState();
    // Pre-fetch data based on the filter
    if (widget.filter == ReportsSection.Portfolio) {
      portfolioController.fetchPortfolioData();
    } else if (widget.filter == ReportsSection.LivePortfolio) {
      portfolioLiveController.fetchPortfolioLiveData();
    } else if (widget.filter == ReportsSection.Ledger) {
      ledgerController.fetchClientLedger();
    } else if (widget.filter == ReportsSection.Confirmation) {
      confirmationController.fetchConfirmationInfo();
    } else if (widget.filter == ReportsSection.ReceivePayment) {
      receiptController.getReceipt();
    } else if (widget.filter == ReportsSection.PortfolioDetails) {
      portfolioDetailsController.fetchPortfolioDetail();
    }
  }

  //Report Page Model All End
  @override
  Widget build(BuildContext context) {
    clear();
    return StreamBuilder<Object>(
        stream: context
            .read<AppState>()
            .timedItem(TabItem.Reports, const Duration(milliseconds: 200), 15),
        builder: (context, snapshot) {
          if (snapshot.data != null) {
            if (widget.filter == ReportsSection.Portfolio) {
              // Don't call fetchPortfolioData() here - it will be called in initState
              _listItems.add(_PortfolioMainView());
              //s _listKey.currentState?.insertItem(_listItems.length - 1);
            } else if (widget.filter == ReportsSection.LivePortfolio) {
              //PortfolioLiveController portfolioLiveController;

              _listItems.add(_livePortfolioView());
              //_listKey.currentState?.insertItem(_listItems.length - 1);
            } else if (widget.filter == ReportsSection.Ledger) {
              _listItems.add(_ledgerView());
              //_listKey.currentState?.insertItem(_listItems.length - 1);
            } else if (widget.filter == ReportsSection.Confirmation) {
              _listItems.add(_buildConfirmationView());
            } else if (widget.filter == ReportsSection.ReceivePayment) {
              _listItems.add(_buildReceiptView());
            } else if (widget.filter == ReportsSection.PortfolioDetails) {
              _listItems.add(_buildPortfolioDetailView());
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

  //Portfolio_Start-----

  Widget _portfolioReportCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Widget child,
    Widget? action,
  }) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
    final mutedColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B);
    final reportTheme = Theme.of(context).copyWith(
      canvasColor: cardColor,
      cardColor: cardColor,
      colorScheme: Theme.of(context).colorScheme.copyWith(
            surface: cardColor,
            onSurface: textColor,
          ),
      textTheme: Theme.of(context).textTheme.apply(
            bodyColor: textColor,
            displayColor: textColor,
          ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
        ),
        dataTextStyle: TextStyle(color: textColor, fontSize: 13),
        dividerThickness: 0.5,
      ),
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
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
      child: Theme(
        data: reportTheme,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(color: mutedColor, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (action != null) action,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _PortfolioMainView() {
    // Don't call fetchPortfolioData() here - it will be called in initState
    return _portfolioReportCard(
      context,
      title: 'Portfolio',
      subtitle: 'Your current holdings and account summary',
      child: MixinBuilder<PortfolioController>(
        init: portfolioController,
        builder: (controller) {
          if (controller.isLoading.value) {
            return const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (controller.portfolio.portfolioMains.isEmpty) {
            return _portfolioEmptyState(
              context,
              'No portfolio holdings are currently available.',
            );
          }
          return SingleChildScrollView(
            child: _portFolioTable(context, controller),
          );
        },
      ),
    );
  }

  Widget _portfolioEmptyState(BuildContext context, String message) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final color = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(Icons.insert_chart_outlined_rounded, size: 36, color: color),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }

  Widget _portFolioTable(
    BuildContext context,
    PortfolioController portfolioController,
  ) {
    List<Portfolio.PortfolioMain> mainList =
        portfolioController.portfolio.portfolioMains;
    Portfolio.SubTotal marginableSubtotal =
        portfolioController.portfolio.marginableSubTotal;
    Portfolio.SubTotal nonMarginableSubtotal =
        portfolioController.portfolio.nonMarginableSubTotal;
    Portfolio.SubTotal grandSubtotal =
        portfolioController.portfolio.grandSubTotal;
    List<Portfolio.PortfolioMain> marginableList = [];
    List<Portfolio.PortfolioMain> nonMarginableList = [];
    for (var element in mainList) {
      if (element.margin == "False") {
        nonMarginableList.add(element);
      } else if (element.margin == "True") {
        marginableList.add(element);
      }
    }

    nonMarginableList.add(Portfolio.PortfolioMain(
      sl: "",
      instrument: "SUB-TOTAL",
      margin: "False",
      free: "",
      lock: "",
      avgPrice: "",
      marketRate: "",
      percentage: "",
      total: "",
      marketValue: nonMarginableSubtotal.subMarketValue.toString(),
      gainLoss: nonMarginableSubtotal.subRealisedGainLoss.toString(),
      totalCost: nonMarginableSubtotal.subTotalCost.toString(),
    ));

    nonMarginableList.add(Portfolio.PortfolioMain(
      sl: "",
      instrument: "GRAND-TOTAL",
      margin: "False",
      free: "",
      lock: "",
      avgPrice: "",
      marketRate: "",
      percentage: "",
      total: "",
      marketValue: grandSubtotal.subMarketValue.toString(),
      gainLoss: grandSubtotal.subRealisedGainLoss.toString(),
      totalCost: grandSubtotal.subTotalCost.toString(),
    ));

    marginableList.add(Portfolio.PortfolioMain(
      sl: "",
      instrument: "SUB-TOTAL",
      margin: "True",
      free: "",
      lock: "",
      avgPrice: "",
      marketRate: "",
      percentage: "",
      total: "",
      marketValue: marginableSubtotal.subMarketValue.toString(),
      gainLoss: marginableSubtotal.subRealisedGainLoss.toString(),
      totalCost: marginableSubtotal.subTotalCost.toString(),
    ));

    List<Portfolio.PortfolioPendingIpoApp> pendingIpo =
        portfolioController.portfolio.portfolioPendingIpoApps;

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16, left: 16),
                  child: Text(
                    'Marginable',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: MaterialStateColor.resolveWith(
                      (states) => Colors.teal[200] ?? Colors.teal,
                    ),
                    dataRowMinHeight: double.parse('32'),
                    columnSpacing: 24,
                    columns: const [
                      DataColumn(label: Text("SL")),
                      DataColumn(label: Text("Instrument")),
                      DataColumn(label: Text("Total")),
                      DataColumn(label: Text("Free")),
                      DataColumn(label: Text("Lock")),
                      DataColumn(label: Text("Avg Price")),
                      DataColumn(label: Text("Total Cost")),
                      DataColumn(label: Text("Market Rate")),
                      DataColumn(label: Text("Market Value")),
                      DataColumn(label: Text("Gain/Loss")),
                      DataColumn(label: Text("PE Ratio")),
                    ],
                    rows: marginableList
                        .map(
                          (e) => DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  marginableList.indexOf(e) + 1 ==
                                          marginableList.length
                                      ? ""
                                      : (marginableList.indexOf(e) + 1)
                                          .toString(),
                                ),
                              ),
                              DataCell(
                                Text(
                                  e.instrument,
                                  style: TextStyle(
                                    fontWeight: marginableList.indexOf(e) + 1 ==
                                            marginableList.length
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(Text(e.total)),
                              DataCell(Text(e.free)),
                              DataCell(Text(e.lock)),
                              DataCell(Text(e.avgPrice)),
                              DataCell(
                                Text(
                                  AppConstants.roundDown(
                                    double.parse(e.totalCost.replaceAll(
                                      RegExp(','),
                                      '',
                                    )),
                                    2,
                                  ).toString(),
                                  style: TextStyle(
                                    fontWeight: marginableList.indexOf(e) + 1 ==
                                            marginableList.length
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(Text(e.marketRate)),
                              DataCell(
                                Text(
                                  AppConstants.roundDown(
                                    double.parse(e.marketValue.replaceAll(
                                      RegExp(','),
                                      '',
                                    )),
                                    2,
                                  ).toString(),
                                  style: TextStyle(
                                    fontWeight: marginableList.indexOf(e) + 1 ==
                                            marginableList.length
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  AppConstants.roundDown(
                                    double.parse(e.gainLoss.replaceAll(
                                      RegExp(','),
                                      '',
                                    )),
                                    2,
                                  ).toString(),
                                  style: TextStyle(
                                    color: double.parse(e.gainLoss.replaceAll(
                                      RegExp(','),
                                      '',
                                    )).isNegative
                                        ? Colors.red
                                        : Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color,
                                    fontWeight: marginableList.indexOf(e) + 1 ==
                                            marginableList.length
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(Text(e.percentage.toString())),
                            ],
                            onSelectChanged: (value) {
                              //print(e.total);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Non Marginable',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: MaterialStateColor.resolveWith(
                      (states) => Colors.teal[200] ?? Colors.teal,
                    ),
                    dataRowMinHeight: double.parse('32'),
                    columnSpacing: 24,
                    columns: const [
                      DataColumn(label: Text("SL")),
                      DataColumn(label: Text("Instrument")),
                      DataColumn(label: Text("Total")),
                      DataColumn(label: Text("Free")),
                      DataColumn(label: Text("Lock")),
                      DataColumn(label: Text("Avg Price")),
                      DataColumn(label: Text("Total Cost")),
                      DataColumn(label: Text("Market Rate")),
                      DataColumn(label: Text("Market Value")),
                      DataColumn(label: Text("Gain/Loss")),
                      DataColumn(label: Text("PE Ratio")),
                    ],
                    rows: nonMarginableList
                        .map(
                          (e) => DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  (nonMarginableList.indexOf(e) + 1 ==
                                              nonMarginableList.length ||
                                          nonMarginableList.indexOf(e) + 1 ==
                                              nonMarginableList.length - 1)
                                      ? ""
                                      : (nonMarginableList.indexOf(e) + 1)
                                          .toString(),
                                ),
                              ),
                              DataCell(
                                Text(
                                  e.instrument,
                                  style: TextStyle(
                                    fontWeight: (nonMarginableList.indexOf(e) +
                                                    1 ==
                                                nonMarginableList.length ||
                                            nonMarginableList.indexOf(e) + 1 ==
                                                nonMarginableList.length - 1)
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(Text(e.total)),
                              DataCell(Text(e.free)),
                              DataCell(Text(e.lock)),
                              DataCell(Text(e.avgPrice)),
                              DataCell(
                                Text(
                                  AppConstants.roundDown(
                                    double.parse(e.totalCost.replaceAll(
                                      RegExp(','),
                                      '',
                                    )),
                                    2,
                                  ).toString(),
                                  style: TextStyle(
                                    fontWeight: (nonMarginableList.indexOf(e) +
                                                    1 ==
                                                nonMarginableList.length ||
                                            nonMarginableList.indexOf(e) + 1 ==
                                                nonMarginableList.length - 1)
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(Text(e.marketRate)),
                              DataCell(
                                Text(
                                  AppConstants.roundDown(
                                    double.parse(e.marketValue.replaceAll(
                                      RegExp(','),
                                      '',
                                    )),
                                    2,
                                  ).toString(),
                                  style: TextStyle(
                                    fontWeight: (nonMarginableList.indexOf(e) +
                                                    1 ==
                                                nonMarginableList.length ||
                                            nonMarginableList.indexOf(e) + 1 ==
                                                nonMarginableList.length - 1)
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  AppConstants.roundDown(
                                    double.parse(e.gainLoss.replaceAll(
                                      RegExp(','),
                                      '',
                                    )),
                                    2,
                                  ).toString(),
                                  style: TextStyle(
                                    color: double.parse(e.gainLoss.replaceAll(
                                      RegExp(','),
                                      '',
                                    )).isNegative
                                        ? Colors.red
                                        : Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color,
                                    fontWeight: (nonMarginableList.indexOf(e) +
                                                    1 ==
                                                nonMarginableList.length ||
                                            nonMarginableList.indexOf(e) + 1 ==
                                                nonMarginableList.length - 1)
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  e.percentage.toString(),
                                  style: TextStyle(
                                    fontWeight:
                                        nonMarginableList.indexOf(e) + 1 ==
                                                nonMarginableList.length
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                            onSelectChanged: (value) {
                              //print(e.total);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 8.0),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Applied IPO Info',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowColor: MaterialStateColor.resolveWith(
                      (states) => Colors.teal[200] ?? Colors.teal,
                    ),
                    dataRowMinHeight: double.parse('32'),
                    columnSpacing: 24,
                    columns: const [
                      DataColumn(label: Text("SL")),
                      DataColumn(label: Text("Ipo Name")),
                      DataColumn(label: Text("Ipo Amount")),
                      DataColumn(label: Text("Applied Date")),
                    ],
                    rows: pendingIpo
                        .map(
                          (e) => DataRow(
                            cells: [
                              DataCell(Text(e.sl)),
                              DataCell(Text(e.ipoName)),
                              DataCell(Text(e.ipoAmount)),
                              DataCell(Text(e.appliedDate)),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20.0),
                _finalCalculation(portfolioController.portfolio),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _finalCalculation(Portfolio.PortfolioModel portfolio) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        headingRowHeight: 8,
        dataRowMinHeight: 48,
        columns: const [
          DataColumn(label: Text("")),
          DataColumn(label: Text("")),
          DataColumn(label: Text("")),
          DataColumn(label: Text("")),
        ],
        rows: [
          DataRow(cells: [
            const DataCell(Text('Total Buy Cost:')),
            DataCell(Text(portfolio.totalBuyCost.toString())),
            const DataCell(Text('Market Value:')),
            DataCell(Text(portfolio.marketValue.toString())),
          ]),
          DataRow(
            cells: [
              const DataCell(Text('Matured Balance:')),
              DataCell(Text(portfolio.maturedBalance.toString())),
              const DataCell(Text('Equity(All Instrument):')),
              DataCell(Text(portfolio.equity.toString())),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Sale Receivable:')),
              DataCell(Text(portfolio.saleReceivable.toString())),
              const DataCell(Text('')),
              const DataCell(Text('')),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Ledger Balance:')),
              DataCell(Text(portfolio.ledgerBalance.toString())),
              const DataCell(Text('')),
              const DataCell(Text('')),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('')),
              const DataCell(Text('')),
              const DataCell(Text('Realised Gain/Loss:')),
              DataCell(Text(portfolio.realisedGainLoss.toString())),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Accrued Charges:')),
              DataCell(Text(portfolio.accredCharges.toString())),
              const DataCell(Text('Un Realised Capital gain/loss:')),
              DataCell(Text(portfolio.unRealisedCapitalGainLoss.toString())),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Charges & Fees:')),
              DataCell(Text(portfolio.chargesAndFees.toString())),
              const DataCell(Text(
                'Total Capital Gain/Loss:',
                style: TextStyle(fontWeight: FontWeight.bold),
              )),
              DataCell(Text(portfolio.totalCapitalGainLoss.toString())),
            ],
          ),
        ],
      ),
    );
  }

  //Portfolio_End

  // Live Portfolio Start

  Widget _livePortfolioView() {
    return _portfolioReportCard(
      context,
      title: 'Live Portfolio',
      subtitle: 'Live holdings and current market valuation',
      action: IconButton(
        tooltip: 'Refresh live portfolio',
        onPressed: portfolioLiveController.isLoading.value
            ? null
            : portfolioLiveController.fetchPortfolioLiveData,
        icon: Icon(
          Icons.refresh_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      child: MixinBuilder<PortfolioLiveController>(
        init: portfolioLiveController,
        builder: (controller) {
          if (controller.isLoading.value) {
            return const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (controller.portfolio.portfolioMains.isEmpty) {
            return _portfolioEmptyState(
              context,
              'No live portfolio holdings are currently available.',
            );
          }
          return _portFolioLiveTable(context, controller);
        },
      ),
    );
  }

  Widget _portFolioLiveTable(
    BuildContext context,
    PortfolioLiveController portfolioLiveController,
  ) {
    List<PortfolioLive.PortfolioMain> mainList =
        portfolioLiveController.portfolio.portfolioMains;
    PortfolioLive.SubTotalLive marginableSubtotal =
        portfolioLiveController.portfolio.marginableSubTotal;
    PortfolioLive.SubTotalLive nonMarginableSubtotal =
        portfolioLiveController.portfolio.nonMarginableSubTotal;
    PortfolioLive.SubTotalLive grandSubtotal =
        portfolioLiveController.portfolio.grandSubTotal;
    List<PortfolioLive.PortfolioMain> marginableList = [];
    List<PortfolioLive.PortfolioMain> nonMarginableList = [];
    for (var element in mainList) {
      if (element.margin == "False") {
        nonMarginableList.add(element);
      } else if (element.margin == "True") {
        marginableList.add(element);
      }
    }

    nonMarginableList.add(PortfolioLive.PortfolioMain(
      sl: "",
      instrument: "SUB-TOTAL",
      margin: "False",
      free: "",
      lock: "",
      avgPrice: "",
      marketRate: "",
      percentage: "",
      total: "",
      marketValue: nonMarginableSubtotal.subMarketValue.toString(),
      gainLoss: nonMarginableSubtotal.subRealisedGainLoss.toString(),
      totalCost: nonMarginableSubtotal.subTotalCost.toString(),
    ));

    nonMarginableList.add(PortfolioLive.PortfolioMain(
      sl: "",
      instrument: "GRAND-TOTAL",
      margin: "False",
      free: "",
      lock: "",
      avgPrice: "",
      marketRate: "",
      percentage: "",
      total: "",
      marketValue: grandSubtotal.subMarketValue.toString(),
      gainLoss: grandSubtotal.subRealisedGainLoss.toString(),
      totalCost: grandSubtotal.subTotalCost.toString(),
    ));

    marginableList.add(PortfolioLive.PortfolioMain(
      sl: "",
      instrument: "SUB-TOTAL",
      margin: "True",
      free: "",
      lock: "",
      avgPrice: "",
      marketRate: "",
      percentage: "",
      total: "",
      marketValue: marginableSubtotal.subMarketValue.toString(),
      gainLoss: marginableSubtotal.subRealisedGainLoss.toString(),
      totalCost: marginableSubtotal.subTotalCost.toString(),
    ));

    return RefreshIndicator(
      onRefresh: () async {
        await portfolioLiveController.fetchPortfolioLiveData();
      },
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16, left: 16),
                    child: Text(
                      'Marginable',
                      style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      showCheckboxColumn: false,
                      headingRowColor: MaterialStateColor.resolveWith(
                        (states) => Colors.teal[200] ?? Colors.teal,
                      ),
                      dataRowMinHeight: double.parse('32'),
                      columnSpacing: 24,
                      columns: const [
                        DataColumn(label: Text("SL")),
                        DataColumn(label: Text("Instrument")),
                        DataColumn(label: Text("Total")),
                        DataColumn(label: Text("Free")),
                        DataColumn(label: Text("Lock")),
                        DataColumn(label: Text("Avg Price")),
                        DataColumn(label: Text("Total Cost")),
                        DataColumn(label: Text("Market Rate")),
                        DataColumn(label: Text("Market Value")),
                        DataColumn(label: Text("Gain/Loss")),
                        DataColumn(label: Text("PE Ratio")),
                      ],
                      rows: marginableList
                          .map((e) => DataRow(
                                cells: [
                                  DataCell(
                                    Text(marginableList.indexOf(e) + 1 ==
                                            marginableList.length
                                        ? ""
                                        : (marginableList.indexOf(e) + 1)
                                            .toString()),
                                  ),
                                  DataCell(
                                    Text(
                                      e.instrument,
                                      style: TextStyle(
                                          fontWeight:
                                              marginableList.indexOf(e) + 1 ==
                                                      marginableList.length
                                                  ? FontWeight.bold
                                                  : FontWeight.normal),
                                    ),
                                  ),
                                  DataCell(Text(e.total)),
                                  DataCell(Text(e.free)),
                                  DataCell(Text(e.lock)),
                                  DataCell(Text(e.avgPrice)),
                                  DataCell(Text(
                                    AppConstants.roundDown(
                                            double.parse(e.totalCost
                                                .replaceAll(RegExp(','), '')),
                                            2)
                                        .toString(),
                                    style: TextStyle(
                                        fontWeight:
                                            marginableList.indexOf(e) + 1 ==
                                                    marginableList.length
                                                ? FontWeight.bold
                                                : FontWeight.normal),
                                  )),
                                  DataCell(Text(e.marketRate)),
                                  DataCell(Text(
                                    AppConstants.roundDown(
                                            double.parse(e.marketValue
                                                .replaceAll(RegExp(','), '')),
                                            2)
                                        .toString(),
                                    style: TextStyle(
                                        fontWeight:
                                            marginableList.indexOf(e) + 1 ==
                                                    marginableList.length
                                                ? FontWeight.bold
                                                : FontWeight.normal),
                                  )),
                                  DataCell(
                                    Text(
                                      AppConstants.roundDown(
                                              double.parse(e.gainLoss
                                                  .replaceAll(RegExp(','), '')),
                                              2)
                                          .toString(),
                                      style: TextStyle(
                                          color: double.parse(e.gainLoss
                                                      .replaceAll(
                                                          RegExp(','), ''))
                                                  .isNegative
                                              ? Colors.red
                                              : Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge!
                                                  .color,
                                          fontWeight:
                                              marginableList.indexOf(e) + 1 ==
                                                      marginableList.length
                                                  ? FontWeight.bold
                                                  : FontWeight.normal),
                                    ),
                                  ),
                                  DataCell(Text(e.percentage.toString())),
                                ],
                                onSelectChanged: (value) {
                                  //print(e.total);
                                },
                              ))
                          .toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Non Marginable',
                      style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      showCheckboxColumn: false,
                      headingRowColor: MaterialStateColor.resolveWith(
                        (states) => Colors.teal[200] ?? Colors.teal,
                      ),
                      dataRowMinHeight: double.parse('32'),
                      columnSpacing: 24,
                      columns: const [
                        DataColumn(label: Text("SL")),
                        DataColumn(label: Text("Instrument")),
                        DataColumn(label: Text("Total")),
                        DataColumn(label: Text("Free")),
                        DataColumn(label: Text("Lock")),
                        DataColumn(label: Text("Avg Price")),
                        DataColumn(label: Text("Total Cost")),
                        DataColumn(label: Text("Market Rate")),
                        DataColumn(label: Text("Market Value")),
                        DataColumn(label: Text("Gain/Loss")),
                        DataColumn(label: Text("PE Ratio")),
                      ],
                      rows: nonMarginableList
                          .map((e) => DataRow(
                                cells: [
                                  DataCell(
                                    Text((nonMarginableList.indexOf(e) + 1 ==
                                                nonMarginableList.length ||
                                            nonMarginableList.indexOf(e) + 1 ==
                                                nonMarginableList.length - 1)
                                        ? ""
                                        : (nonMarginableList.indexOf(e) + 1)
                                            .toString()),
                                  ),
                                  DataCell(
                                    Text(
                                      e.instrument,
                                      style: TextStyle(
                                          fontWeight: (nonMarginableList
                                                              .indexOf(e) +
                                                          1 ==
                                                      nonMarginableList
                                                          .length ||
                                                  nonMarginableList.indexOf(e) +
                                                          1 ==
                                                      nonMarginableList.length -
                                                          1)
                                              ? FontWeight.bold
                                              : FontWeight.normal),
                                    ),
                                  ),
                                  DataCell(Text(e.total)),
                                  DataCell(Text(e.free)),
                                  DataCell(Text(e.lock)),
                                  DataCell(Text(e.avgPrice)),
                                  DataCell(Text(
                                    AppConstants.roundDown(
                                            double.parse(e.totalCost
                                                .replaceAll(RegExp(','), '')),
                                            2)
                                        .toString(),
                                    style: TextStyle(
                                        fontWeight: (nonMarginableList
                                                            .indexOf(e) +
                                                        1 ==
                                                    nonMarginableList.length ||
                                                nonMarginableList.indexOf(e) +
                                                        1 ==
                                                    nonMarginableList.length -
                                                        1)
                                            ? FontWeight.bold
                                            : FontWeight.normal),
                                  )),
                                  DataCell(Text(e.marketRate)),
                                  DataCell(Text(
                                    AppConstants.roundDown(
                                            double.parse(e.marketValue
                                                .replaceAll(RegExp(','), '')),
                                            2)
                                        .toString(),
                                    style: TextStyle(
                                        fontWeight: (nonMarginableList
                                                            .indexOf(e) +
                                                        1 ==
                                                    nonMarginableList.length ||
                                                nonMarginableList.indexOf(e) +
                                                        1 ==
                                                    nonMarginableList.length -
                                                        1)
                                            ? FontWeight.bold
                                            : FontWeight.normal),
                                  )),
                                  DataCell(
                                    Text(
                                      AppConstants.roundDown(
                                              double.parse(e.gainLoss
                                                  .replaceAll(RegExp(','), '')),
                                              2)
                                          .toString(),
                                      style: TextStyle(
                                          color: double.parse(e.gainLoss
                                                      .replaceAll(
                                                          RegExp(','), ''))
                                                  .isNegative
                                              ? Colors.red
                                              : Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge!
                                                  .color,
                                          fontWeight: (nonMarginableList
                                                              .indexOf(e) +
                                                          1 ==
                                                      nonMarginableList
                                                          .length ||
                                                  nonMarginableList.indexOf(e) +
                                                          1 ==
                                                      nonMarginableList.length -
                                                          1)
                                              ? FontWeight.bold
                                              : FontWeight.normal),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      e.percentage.toString(),
                                      style: TextStyle(
                                          fontWeight:
                                              (nonMarginableList.indexOf(e) +
                                                          1 ==
                                                      nonMarginableList.length)
                                                  ? FontWeight.bold
                                                  : FontWeight.normal),
                                    ),
                                  ),
                                ],
                                onSelectChanged: (value) {
                                  //print(e.total);
                                },
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.0),
            _finalCalculationLive(portfolioLiveController.portfolio),
          ],
        ),
      ),
    );
  }

  Widget _finalCalculationLive(PortfolioLive.PortfolioLiveModel portfolio) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        headingRowHeight: 8,
        dataRowHeight: 48,
        columns: const [
          DataColumn(label: Text("")),
          DataColumn(label: Text("")),
          DataColumn(label: Text("")),
          DataColumn(label: Text("")),
        ],
        rows: [
          DataRow(cells: [
            const DataCell(Text('Total Buy Cost:')),
            DataCell(Text(portfolio.totalBuyCost.toString())),
            const DataCell(Text('Market Value:')),
            DataCell(Text(portfolio.marketValue.toString())),
          ]),
          DataRow(
            cells: [
              const DataCell(Text('Matured Balance:')),
              DataCell(Text(portfolio.maturedBalance.toString())),
              const DataCell(Text('Equity(All Instrument):')),
              DataCell(Text(portfolio.equity.toString())),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Sale Receivable:')),
              DataCell(Text(portfolio.saleReceivable.toString())),
              const DataCell(Text('')),
              const DataCell(Text('')),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Ledger Balance:')),
              DataCell(Text(portfolio.ledgerBalance.toString())),
              const DataCell(Text('')),
              const DataCell(Text('')),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('')),
              const DataCell(Text('')),
              const DataCell(Text('Realised Gain/Loss:')),
              DataCell(Text(portfolio.realisedGainLoss.toString())),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Accrued Charges:')),
              DataCell(Text(portfolio.accredCharges.toString())),
              const DataCell(Text('Un Realised Capital gain/loss:')),
              DataCell(Text(portfolio.unRealisedCapitalGainLoss.toString())),
            ],
          ),
          DataRow(
            cells: [
              const DataCell(Text('Charges & Fees:')),
              DataCell(Text(portfolio.chargesAndFees.toString())),
              const DataCell(Text(
                'Total Capital Gain/Loss:',
                style: TextStyle(fontWeight: FontWeight.bold),
              )),
              DataCell(Text(portfolio.totalCapitalGainLoss.toString())),
            ],
          ),
        ],
      ),
    );
  }

  //Live Portfolio End

  // Ledger Start ----

  Widget _ledgerView() {
    return _portfolioReportCard(
      context,
      title: 'Ledger',
      subtitle: 'Review account transactions for a selected date range',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => _reportDateRangeTile(
              context,
              label: 'Transaction period',
              dateRange:
                  '${datePickerController.startDate.value}  —  ${datePickerController.endDate.value}',
              onTap: () => _bottomSheetDatePicker(context),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (ledgerController.isLoading.value) {
              return _reportLoadingState(context);
            }
            if (ledgerController.ledgerInfo.ledgerMains.isEmpty) {
              return _reportEmptyState(
                context,
                'No transactions found for the selected dates.',
              );
            }
            return _ledgerTable(context);
          }),
        ],
      ),
    );
  }

  Widget _reportDateRangeTile(
    BuildContext context, {
    required String label,
    required String dateRange,
    required VoidCallback onTap,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return Material(
      color: primary.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.calendar_month_rounded, color: primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateRange,
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFF8FAFC)
                            : const Color(0xFF172033),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_calendar_outlined, color: primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reportLoadingState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
          strokeWidth: 2.5,
        ),
      ),
    );
  }

  Widget _reportEmptyState(BuildContext context, String message) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 34,
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  void _bottomSheetDatePicker(BuildContext context) {
    DateTime rangeStartDate = DateTime.now().subtract(const Duration(days: 30));
    DateTime rangeEndDate = DateTime.now();
    final theme = Theme.of(context);
    final isDark = theme.colorScheme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (builder) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select transaction period',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.38,
                  child: SfDateRangePicker(
                    backgroundColor: cardColor,
                    headerStyle: DateRangePickerHeaderStyle(
                      backgroundColor: primary.withValues(alpha: 0.08),
                      textStyle: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selectionColor: primary,
                    startRangeSelectionColor: primary,
                    endRangeSelectionColor: primary,
                    rangeSelectionColor: primary.withValues(alpha: 0.18),
                    todayHighlightColor: primary,
                    monthCellStyle: DateRangePickerMonthCellStyle(
                      textStyle: TextStyle(color: textColor),
                      todayTextStyle: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w700,
                      ),
                      disabledDatesTextStyle:
                          TextStyle(color: textColor.withValues(alpha: 0.3)),
                    ),
                    monthViewSettings: DateRangePickerMonthViewSettings(
                      viewHeaderStyle: DateRangePickerViewHeaderStyle(
                        textStyle: TextStyle(
                          color: textColor.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    maxDate: DateTime.now(),
                    minDate: DateTime(2000, 1, 1),
                    onSelectionChanged: (args) {
                      if (args.value is PickerDateRange) {
                        rangeStartDate = args.value.startDate ?? rangeStartDate;
                        rangeEndDate = args.value.endDate ?? rangeStartDate;
                      }
                    },
                    selectionMode: DateRangePickerSelectionMode.range,
                    initialSelectedRange: PickerDateRange(
                      DateTime.now().subtract(const Duration(days: 30)),
                      DateTime.now(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      ledgerController.setFromDate(rangeStartDate);
                      ledgerController.setToDate(rangeEndDate);
                      ledgerController.fetchClientLedger();
                      datePickerController.setFromDate(rangeStartDate);
                      datePickerController.setToDate(rangeEndDate);
                      Navigator.pop(builder);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text(
                      'Apply date range',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _ledgerTable(BuildContext context) {
    List<LedgerMain> mainList = ledgerController.ledgerInfo.ledgerMains;

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      //shrinkWrap: true,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll(
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              ),
              headingTextStyle: TextStyle(
                color:
                    Theme.of(context).colorScheme.brightness == Brightness.dark
                        ? const Color(0xFFF8FAFC)
                        : const Color(0xFF172033),
                fontWeight: FontWeight.w700,
              ),
              dataTextStyle: TextStyle(
                color:
                    Theme.of(context).colorScheme.brightness == Brightness.dark
                        ? const Color(0xFFF8FAFC)
                        : const Color(0xFF172033),
              ),
              dataRowMinHeight: 42,
              dividerThickness: 0.5,
              columnSpacing: 24,
              columns: const [
                DataColumn(label: Text("Date")),
                DataColumn(label: Text("Type")),
                DataColumn(label: Text("Instrument")),
                DataColumn(label: Text("Quantity")),
                DataColumn(label: Text("Rate")),
                DataColumn(label: Text("Debit")),
                DataColumn(label: Text("Credit")),
                DataColumn(label: Text("Commission")),
                DataColumn(label: Text("Balance")),
              ],
              rows: mainList
                  .map((e) => DataRow(cells: [
                        DataCell(Text(e.date)),
                        DataCell(Text(e.type)),
                        DataCell(Text(e.instrument)),
                        DataCell(Text(e.quantity)),
                        DataCell(Text(e.rate)),
                        DataCell(Text(e.debit)),
                        DataCell(Text(e.credit)),
                        DataCell(Text(e.commission)),
                        DataCell(Text(e.balance)),
                      ]))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Ledger End ----

  // Confirmation Start ----

  Widget _buildConfirmationView() {
    final baseTheme = Theme.of(context);
    final isDark = baseTheme.colorScheme.brightness == Brightness.dark;
    final primary = baseTheme.colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
    final datePickerTheme = baseTheme.copyWith(
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: primary,
        onPrimary: Colors.white,
        surface: cardColor,
        onSurface: textColor,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: cardColor,
        headerBackgroundColor: primary,
        headerForegroundColor: Colors.white,
        dayForegroundColor: WidgetStatePropertyAll(textColor),
        todayForegroundColor: WidgetStatePropertyAll(primary),
        todayBackgroundColor: WidgetStatePropertyAll(
          primary.withValues(alpha: 0.12),
        ),
        yearForegroundColor: WidgetStatePropertyAll(textColor),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: primary),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: primary),
      ),
      dialogTheme: DialogThemeData(backgroundColor: cardColor),
    );

    return _portfolioReportCard(
      context,
      title: 'Confirmation',
      subtitle: 'Daily trade activity and closing balance',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Theme(
            data: datePickerTheme,
            child: FormBuilderDateTimePicker(
              name: 'trade_date',
              initialValue: DateTime.now(),
              inputType: InputType.date,
              format: DateFormat.yMd(),
              decoration: InputDecoration(
                labelText: 'Trade date',
                labelStyle: TextStyle(
                  color: isDark
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF64748B),
                ),
                filled: true,
                fillColor: primary.withValues(alpha: 0.06),
                prefixIcon: Icon(
                  Icons.event_available_outlined,
                  color: primary,
                ),
                suffixIcon: Icon(Icons.expand_more_rounded, color: primary),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: primary.withValues(alpha: 0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: primary, width: 1.5),
                ),
              ),
              onChanged: (DateTime? value) {
                if (value != null) {
                  final formatted = DateFormat('MM/dd/yyyy').format(value);
                  confirmationController.setDate(formatted);
                  confirmationController.fetchConfirmationInfo();
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (confirmationController.isLoading.value) {
              return _reportLoadingState(context);
            }
            return _confirmationTable();
          }),
        ],
      ),
    );
  }

  Widget _confirmationTable() {
    List<ConfirmationMain> confirmationData =
        confirmationController.confirmation.confirmationMains;
    if (confirmationData.isEmpty) {
      return _reportEmptyState(
        context,
        'No confirmation details found for this trade date.',
      );
    } else {
      return SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _reportDataTable(
                context,
                columns: const [
                  DataColumn(label: Text("Exch")),
                  DataColumn(label: Text("Code")),
                  DataColumn(label: Text("Instrument")),
                  DataColumn(label: Text("Buy Qty")),
                  DataColumn(label: Text("Buy Rate")),
                  DataColumn(label: Text("Buy Amount")),
                  DataColumn(label: Text("Sale Qty")),
                  DataColumn(label: Text("Sale Rate")),
                  DataColumn(label: Text("Sale Amount")),
                  DataColumn(label: Text("Bal Qty")),
                  DataColumn(label: Text("Com (B+S)")),
                  DataColumn(label: Text("Balance")),
                  DataColumn(label: Text("NAOT")),
                ],
                rows: confirmationData
                    .map(
                      (e) => DataRow(cells: [
                        DataCell(Text(e.exch)),
                        DataCell(Text(e.code)),
                        DataCell(Text(e.instrument)),
                        DataCell(Text(e.buyQty)),
                        DataCell(Text(e.buyRate)),
                        DataCell(Text(e.buyAmt)),
                        DataCell(Text(e.saleQty)),
                        DataCell(Text(e.saleRate)),
                        DataCell(Text(e.saleAmt)),
                        DataCell(Text(e.balQty)),
                        DataCell(Text(e.comBs)),
                        DataCell(Text(e.balance)),
                        DataCell(Text(e.naot)),
                      ]),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
            _confirmationSummaryCard(context),
          ],
        ),
      );
    }
  }

  Widget _reportDataTable(
    BuildContext context, {
    required List<DataColumn> columns,
    required List<DataRow> rows,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return DataTable(
      headingRowColor: WidgetStatePropertyAll(primary.withValues(alpha: 0.12)),
      headingTextStyle: TextStyle(
        color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033),
        fontWeight: FontWeight.w700,
      ),
      dataTextStyle: TextStyle(
        color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033),
      ),
      dataRowMinHeight: 42,
      columnSpacing: 24,
      dividerThickness: 0.5,
      columns: columns,
      rows: rows,
    );
  }

  Widget _confirmationSummaryCard(BuildContext context) {
    final confirmation = confirmationController.confirmation;
    final summary = <(String, String)>[
      ('Ledger balance before trading', confirmation.ledgerBalBeforeTrading),
      ('Receipt', confirmation.receipt),
      ('Payment', confirmation.payment),
      ('Net amount of trading', confirmation.netAmtOfTrading),
      ('Closing balance of the day', confirmation.colsingBalOfDay),
    ];
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily account summary',
            style: TextStyle(
              color: _reportTextColor(context),
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          ...summary.map((entry) => _buildDataRow(entry.$1, entry.$2)),
        ],
      ),
    );
  }

  Color _reportTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.brightness == Brightness.dark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF172033);
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                color: _reportTextColor(context),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: _reportTextColor(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
  // Confirmation END ------

  // Rec/Pay Start ----

  Widget _buildReceiptView() {
    final theme = Theme.of(context);
    final isDark = theme.colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
    final primary = theme.colorScheme.primary;
    final receiptDateTheme = theme.copyWith(
      colorScheme: theme.colorScheme.copyWith(
        primary: primary,
        onPrimary: Colors.white,
        surface: cardColor,
        onSurface: textColor,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: cardColor,
        headerBackgroundColor: primary,
        headerForegroundColor: Colors.white,
        dayForegroundColor: WidgetStatePropertyAll(textColor),
        todayForegroundColor: WidgetStatePropertyAll(primary),
        todayBackgroundColor:
            WidgetStatePropertyAll(primary.withValues(alpha: 0.12)),
        yearForegroundColor: WidgetStatePropertyAll(textColor),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: primary),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: primary),
      ),
      dialogTheme: DialogThemeData(backgroundColor: cardColor),
    );

    return _portfolioReportCard(
      context,
      title: 'Receive Payment',
      subtitle: 'View deposits and withdrawals for a selected period',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Theme(
            data: receiptDateTheme,
            child: Row(
              children: [
                Expanded(
                  child: _receiptDateField(
                    context,
                    name: 'receipt_from_date',
                    label: 'From date',
                    initialValue: DateFormat('MM/dd/yyyy')
                        .parse(receiptController.formDate.value),
                    onChanged: (value) {
                      if (value != null) {
                        receiptController.setFromDate(
                          DateFormat('MM/dd/yyyy').format(value),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _receiptDateField(
                    context,
                    name: 'receipt_to_date',
                    label: 'To date',
                    initialValue: DateFormat('MM/dd/yyyy')
                        .parse(receiptController.toDate.value),
                    onChanged: (value) {
                      if (value != null) {
                        receiptController.setToDate(
                          DateFormat('MM/dd/yyyy').format(value),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                final fromDate = DateFormat('MM/dd/yyyy')
                    .parse(receiptController.formDate.value);
                final toDate = DateFormat('MM/dd/yyyy')
                    .parse(receiptController.toDate.value);
                if (fromDate.isAfter(toDate)) {
                  Get.snackbar(
                    'Invalid date range',
                    'The start date must be on or before the end date.',
                    snackPosition: SnackPosition.TOP,
                    backgroundColor: isDark
                        ? const Color(0xFF4C1D24)
                        : const Color(0xFFFFE8E8),
                    colorText: textColor,
                    margin: const EdgeInsets.all(16),
                    borderRadius: 14,
                  );
                  return;
                }
                receiptController.getReceipt();
              },
              icon: const Icon(Icons.filter_alt_rounded),
              label: const Text(
                'Apply date range',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (receiptController.isLoading.value) {
              return _reportLoadingState(context);
            }
            if (receiptController.receipt.isEmpty) {
              return _reportEmptyState(
                context,
                'No deposit or withdrawal records found for these dates.',
              );
            }
            return _receiptTable(context);
          }),
        ],
      ),
    );
  }

  Widget _receiptDateField(
    BuildContext context, {
    required String name,
    required String label,
    required DateTime initialValue,
    required ValueChanged<DateTime?> onChanged,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return FormBuilderDateTimePicker(
      name: name,
      initialValue: initialValue,
      inputType: InputType.date,
      format: DateFormat.yMd(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
          fontSize: 13,
        ),
        filled: true,
        fillColor: primary.withValues(alpha: 0.06),
        prefixIcon:
            Icon(Icons.calendar_today_rounded, color: primary, size: 19),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      onChanged: onChanged,
    );
  }

  Widget _receiptTable(BuildContext context) {
    List<ReceiptModel> receiptData = receiptController.receipt;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: _reportDataTable(
        context,
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Voucher No')),
          DataColumn(label: Text('Deposit')),
          DataColumn(label: Text('Withdraw')),
        ],
        rows: receiptData
            .map(
              (e) => DataRow(cells: [
                DataCell(Text(AppConstants.formattedDateReport(e.date))),
                DataCell(Text(e.voucherNo)),
                DataCell(Text(e.deposit)),
                DataCell(Text(e.withdraw)),
              ]),
            )
            .toList(),
      ),
    );
  }

  // Rec/Pay END ------

  // Portfolio Start ----

  Widget _buildPortfolioDetailView() {
    return _portfolioReportCard(
      context,
      title: 'Portfolio Details',
      subtitle: 'Detailed account activity over a selected date range',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => _reportDateRangeTile(
              context,
              label: 'Report period',
              dateRange:
                  '${datePickerController.startDate.value}  —  ${datePickerController.endDate.value}',
              onTap: () => _bottomSheetDatePickerDetail(context),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (portfolioDetailsController.isLoading.value) {
              return _reportLoadingState(context);
            }
            if (portfolioDetailsController
                .detail.portfolioDetailsMains.isEmpty) {
              return _reportEmptyState(
                context,
                'No portfolio details found for the selected dates.',
              );
            }
            return _detailTable();
          }),
        ],
      ),
    );
  }

  void _bottomSheetDatePickerDetail(BuildContext context) {
    DateTime rangeStartDate = DateTime.now().subtract(const Duration(days: 30));
    DateTime rangeEndDate = DateTime.now();
    final theme = Theme.of(context);
    final isDark = theme.colorScheme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final pickerSurface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final pickerText =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
    showModalBottomSheet(
      context: context,
      backgroundColor: pickerSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (builder) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Wrap(
            children: <Widget>[
              Column(
                children: [
                  Text(
                    'Select report period',
                    style: TextStyle(
                      color: pickerText,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.38,
                    child: SfDateRangePicker(
                      backgroundColor: pickerSurface,
                      headerStyle: DateRangePickerHeaderStyle(
                        backgroundColor: primary.withValues(alpha: 0.08),
                        textStyle: TextStyle(
                          color: pickerText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      selectionColor: primary,
                      startRangeSelectionColor: primary,
                      endRangeSelectionColor: primary,
                      rangeSelectionColor: primary.withValues(alpha: 0.18),
                      todayHighlightColor: primary,
                      monthCellStyle: DateRangePickerMonthCellStyle(
                        textStyle: TextStyle(color: pickerText),
                        todayTextStyle: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.w700,
                        ),
                        disabledDatesTextStyle:
                            TextStyle(color: pickerText.withValues(alpha: 0.3)),
                      ),
                      monthViewSettings: DateRangePickerMonthViewSettings(
                        viewHeaderStyle: DateRangePickerViewHeaderStyle(
                          textStyle: TextStyle(
                            color: pickerText.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      maxDate: DateTime.now(),
                      minDate: DateTime(2000, 1, 1),
                      onSelectionChanged: (args) {
                        if (args.value is PickerDateRange) {
                          rangeStartDate =
                              args.value.startDate ?? rangeStartDate;
                          rangeEndDate = args.value.endDate ?? rangeStartDate;
                          //print(rangeStartDate);
                          //print(rangeEndDate);
                        }
                      },
                      selectionMode: DateRangePickerSelectionMode.range,
                      initialSelectedRange: PickerDateRange(
                          DateTime.now().subtract(const Duration(days: 30)),
                          DateTime.now()),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        portfolioDetailsController.setFromDate(rangeStartDate);
                        portfolioDetailsController.setToDate(rangeEndDate);
                        portfolioDetailsController.fetchPortfolioDetail();

                        datePickerController.setFromDate(rangeStartDate);
                        datePickerController.setToDate(rangeEndDate);

                        Navigator.pop(builder);
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text(
                        'Apply date range',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailTable() {
    List<PortfolioDetailsMain> derailMainList =
        portfolioDetailsController.detail.portfolioDetailsMains;

    List<PortfolioDetailsIpo> ipoList =
        portfolioDetailsController.detail.portfolioDetailsIpo;

    List<PortfolioDetailsBonus> bonusList =
        portfolioDetailsController.detail.portfolioDetailsBonus;

    List<PortfolioDetailsRight> rightList =
        portfolioDetailsController.detail.portfolioDetailsRight;

    return SingleChildScrollView(
      //shrinkWrap: true,
      scrollDirection: Axis.vertical,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
                headingRowColor: MaterialStateColor.resolveWith(
                    (states) => Colors.teal[200] ?? Colors.teal),
                dataRowMinHeight: double.parse('32'),
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text("Sl")),
                  DataColumn(label: Text("Instrument")),
                  DataColumn(label: Text("Bought Qty")),
                  DataColumn(label: Text("Bought Cost")),
                  DataColumn(label: Text("Sold Qty")),
                  DataColumn(label: Text("Sold Cost")),
                  DataColumn(label: Text("Realised GainLoss")),
                  DataColumn(label: Text("Balance Qty")),
                  DataColumn(label: Text("Balance Rate")),
                  DataColumn(label: Text("Balance Amount")),
                  DataColumn(label: Text("Market Rate")),
                  DataColumn(label: Text("Market Amount")),
                  DataColumn(label: Text("Unrealised Gain")),
                ],
                rows: derailMainList
                    .map(
                      (e) => DataRow(cells: [
                        DataCell(
                          Text(e.sl),
                        ),
                        DataCell(
                          Text(e.instrument),
                        ),
                        DataCell(
                          Text(e.boughtQty),
                        ),
                        DataCell(
                          Text(e.boughtCost),
                        ),
                        DataCell(
                          Text(e.soldQty),
                        ),
                        DataCell(
                          Text(e.soldCost),
                        ),
                        DataCell(
                          Text(e.realisedGainLoss),
                        ),
                        DataCell(
                          Text(e.balanceQty),
                        ),
                        DataCell(
                          Text(e.balanceRate),
                        ),
                        DataCell(
                          Text(e.balanceAmt),
                        ),
                        DataCell(
                          Text(e.marketRate),
                        ),
                        DataCell(
                          Text(e.marketAmt),
                        ),
                        DataCell(
                          Text(e.unrealisedGain),
                        ),
                      ]),
                    )
                    .toList()),
          ),
          const Divider(),
          const SizedBox(height: 8.0),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Ipo Shares',
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0),
              textAlign: TextAlign.center,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
                headingRowColor: MaterialStateColor.resolveWith(
                    (states) => CustomColors.TableHeaderColor),
                dataRowMinHeight: double.parse('32'),
                columns: const [
                  DataColumn(label: Text("Sl")),
                  DataColumn(label: Text("Instrument")),
                  DataColumn(label: Text("Quantity")),
                  DataColumn(label: Text("Amount")),
                  DataColumn(label: Text("Date")),
                ],
                rows: ipoList
                    .map(
                      (e) => DataRow(cells: [
                        DataCell(
                          Text(e.sl),
                        ),
                        DataCell(
                          Text(e.instrument),
                        ),
                        DataCell(
                          Text(e.quantit),
                        ),
                        DataCell(
                          Text(e.amount),
                        ),
                        DataCell(
                          Text(e.date),
                        ),
                      ]),
                    )
                    .toList()),
          ),
          const Divider(),
          const SizedBox(height: 8.0),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Bonus Shares',
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0),
              textAlign: TextAlign.center,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
                headingRowColor: MaterialStateColor.resolveWith(
                    (states) => CustomColors.TableHeaderColor),
                dataRowMinHeight: double.parse('32'),
                columns: const [
                  DataColumn(label: Text("Sl")),
                  DataColumn(label: Text("Instrument")),
                  DataColumn(label: Text("Quantity")),
                  DataColumn(label: Text("Amount")),
                  DataColumn(label: Text("Date")),
                ],
                rows: rightList
                    .map(
                      (e) => DataRow(cells: [
                        DataCell(
                          Text(e.sl),
                        ),
                        DataCell(
                          Text(e.instrument),
                        ),
                        DataCell(
                          Text(e.quantit),
                        ),
                        DataCell(
                          Text(e.amount),
                        ),
                        DataCell(
                          Text(e.date),
                        ),
                      ]),
                    )
                    .toList()),
          ),
          const Divider(),
          const SizedBox(height: 8.0),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Right Shares',
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0),
              textAlign: TextAlign.center,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
                headingRowColor: MaterialStateColor.resolveWith(
                    (states) => CustomColors.TableHeaderColor),
                dataRowMinHeight: double.parse('32'),
                columns: const [
                  DataColumn(label: Text("Sl")),
                  DataColumn(label: Text("Instrument")),
                  DataColumn(label: Text("Quantity")),
                  DataColumn(label: Text("Amount")),
                  DataColumn(label: Text("Date")),
                ],
                rows: bonusList
                    .map(
                      (e) => DataRow(cells: [
                        DataCell(
                          Text(e.sl),
                        ),
                        DataCell(
                          Text(e.instrument),
                        ),
                        DataCell(
                          Text(e.quantit),
                        ),
                        DataCell(
                          Text(e.amount),
                        ),
                        DataCell(
                          Text(e.date),
                        ),
                      ]),
                    )
                    .toList()),
          ),
          const Divider(),
          const SizedBox(height: 8.0),
          const Divider(),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Opening Share Balance'),
                    Text(portfolioDetailsController.detail.openingShareBal
                        .toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Ledger Balance'),
                    Text(
                        portfolioDetailsController.detail.ledgerBal.toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Portfolio Value Market Price'),
                    Text(portfolioDetailsController
                        .detail.portfolioValueMarketPrice
                        .toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Portfolio Value Cost Price'),
                    Text(portfolioDetailsController
                        .detail.portfolioValueCostPric
                        .toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Deposit'),
                    Text(portfolioDetailsController.detail.deposit.toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Withdrawn Amount'),
                    Text(portfolioDetailsController.detail.withdrawnAmount
                        .toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Charges'),
                    Text(portfolioDetailsController.detail.charges.toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Net Deposit'),
                    Text(portfolioDetailsController.detail.netDeposit
                        .toString()),
                  ],
                ),
              ),
              const Divider(),
              Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Realised Capital Gain/Loss'),
                    Text(portfolioDetailsController
                        .detail.realisedCapitalGainLoss
                        .toString()),
                  ],
                ),
              ),
              const Divider(),
            ],
          ),
        ],
      ),
    );
  }

  // Portfolio END ----
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/IpoController.dart';
import 'package:royal_next_app/controller/cdbl_controller.dart';
import 'package:royal_next_app/controller/cdbl_payment_controller.dart';
import 'package:royal_next_app/controller/confirmation_controller.dart';
import 'package:royal_next_app/controller/eft_status_controller.dart';
import 'package:royal_next_app/controller/ledger_controller.dart';
import 'package:royal_next_app/controller/portfolio_controller.dart';
import 'package:royal_next_app/controller/portfolio_details_controller.dart';
import 'package:royal_next_app/controller/portfolio_live_controller.dart';
import 'package:royal_next_app/controller/receipt_controller.dart';
import 'package:royal_next_app/controller/user_selection_controller.dart';
import 'package:royal_next_app/model/applied_ipo_model.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:royal_next_app/widgets/items/rcl_bank_accounts.dart';

// ignore: must_be_immutable
class FilteredNewsList extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final HomeSection filter;
  // ignore: non_constant_identifier_names
  //final NewsItemType item_type;
  final _listItems = <Widget>[];
  final GlobalKey<SliverAnimatedListState> _listKey = GlobalKey();
  bool _cdblInfoFetchStarted = false;
  bool _appliedIpoFetchStarted = false;

  FilteredNewsList({
    super.key,
    required this.navigatorKey,
    required this.filter,
    // ignore: non_constant_identifier_names
    //required this.item_type
  });

  @override
  Widget build(BuildContext context) {
    clear();
    if (filter == HomeSection.AppliedIPO) {
      if (!_appliedIpoFetchStarted) {
        _appliedIpoFetchStarted = true;
        _ipoController.fetchAppliedIpo();
      }
      return SliverToBoxAdapter(
        child: Obx(() {
          if (_ipoController.isIpoLoading.value) {
            return const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (_ipoController.appliedIpoList.isEmpty) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _contentPanelColor(context),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _contentSectionHeader(
                    context,
                    icon: Icons.receipt_long_outlined,
                    title: 'Applied IPO',
                    subtitle: 'Your IPO application history',
                  ),
                  _emptyContentState(
                    context,
                    icon: Icons.inbox_outlined,
                    message: 'No IPO applications found.',
                  ),
                ],
              ),
            );
          }
          return _appliedIpoPanel(context, _ipoController.appliedIpoInfo);
        }),
      );
    }

    if (filter == HomeSection.CodeList) {
      return SliverToBoxAdapter(child: _codeList(context));
    }

    if (filter == HomeSection.RclBankAccount) {
      return SliverToBoxAdapter(
        child: RclBankAccounts(
          onClientCodeChanged: (_) {
            cdblPaymentController.fetchPaymentInfo();
            portfolioController.fetchPortfolioData();
            portfolioLiveController.fetchPortfolioLiveData();
            ledgerController.fetchClientLedger();
            confirmationController.fetchConfirmationInfo();
            receiptController.getReceipt();
            portfolioDetailsController.fetchPortfolioDetail();
            cdblController.fetchCdblInfo();
            _ipoController.fetchIpoGenieStatus();
            _ipoController.fetchAppliedIpo();
            eftStatusController.fetchEftStatus();
          },
        ),
      );
    }

    return StreamBuilder<Object>(
        stream: context
            .read<AppState>()
            .timedItem(TabItem.Home, const Duration(milliseconds: 200), 15),
        builder: (context, snapshot) {
          if (snapshot.data != null) {
            //var article =
            //Article.fromJson(snapshot.data! as Map<String, dynamic>);

            if (filter == HomeSection.Acknowledgement) {
              if (!_cdblInfoFetchStarted) {
                _cdblInfoFetchStarted = true;
                cdblController.fetchCdblInfo();
              }
              _listItems.add(_cdblInfoData(context));
              //_listKey.currentState?.insertItem(_listItems.length - 1);
            }

            /*if (filter == HomeSection.CDBLPaymentInfo) {
              cdblPaymentController.fetchPaymentInfo();
              if (cdblPaymentController.paymentList.isNotEmpty) {
                //_listItems.add(_cdblPaymentInfo());
                _listItems.add(_appliedIpo());
              } else {
                CustomCircularProgressIndicator(
                  logo: Image.asset('assets/logo/icon.png'),
                  strokeWidth: 4.0,
                  color1: Colors.blue,
                  color2: Colors.red,
                );
              }

              //_listKey.currentState?.insertItem(_listItems.length - 1);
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

  var isLoading = true.obs;

  final CdblPaymentController cdblPaymentController =
      Get.put(CdblPaymentController());
  final CdblController cdblController = Get.put(CdblController());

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

  final IpoController _ipoController = Get.put(IpoController());

  final EftStatusController eftStatusController =
      Get.put(EftStatusController());

  Widget _codeList(BuildContext context) {
    final codes = userCodesFromJson(
      AppConstants.sharedPreference.read('userCodes')?.toString() ?? '[]',
    );
    final selectionController = Get.find<UserSelectionController>();

    return Obx(() {
      final selectedCode = selectionController.selectedUserCode.value;
      final colorScheme = Theme.of(context).colorScheme;

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _contentPanelColor(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _contentSectionHeader(
              context,
              icon: Icons.account_balance_rounded,
              title: 'Trading accounts',
              subtitle: 'Choose an account to continue',
            ),
            const SizedBox(height: 14),
            if (codes.isEmpty)
              _emptyContentState(
                context,
                icon: Icons.person_off_outlined,
                message: 'No trading accounts are available.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: codes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final user = codes[index];
                  final isSelected = user.rCode == selectedCode;
                  return Material(
                    color: isSelected
                        ? colorScheme.primary.withValues(alpha: 0.08)
                        : _contentPanelColor(context),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        AppConstants.sharedPreference
                            .write('aCode', user.rCode);
                        AppConstants.sharedPreference
                            .write('selectedUser', user);
                        selectionController.updateSelectedUser(
                          user.name,
                          user.rCode,
                        );
                        showOkDialog(
                          context,
                          user.name,
                          user.rCode,
                          user.ledgerBal,
                          user.matureBal,
                        );
                        cdblPaymentController.fetchPaymentInfo();
                        portfolioController.fetchPortfolioData();
                        portfolioLiveController.fetchPortfolioLiveData();
                        ledgerController.fetchClientLedger();
                        confirmationController.fetchConfirmationInfo();
                        receiptController.getReceipt();
                        portfolioDetailsController.fetchPortfolioDetail();
                        cdblController.fetchCdblInfo();
                        _ipoController.fetchIpoGenieStatus();
                        _ipoController.fetchAppliedIpo();
                        eftStatusController.fetchEftStatus();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.outlineVariant,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              child: Text(user.sl),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${user.rCode} · ${user.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _contentPrimaryTextColor(context),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      _balanceBadge(
                                        'Ledger',
                                        user.ledgerBal,
                                        colorScheme,
                                      ),
                                      _balanceBadge(
                                        'Mature',
                                        user.matureBal,
                                        colorScheme,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.chevron_right_rounded,
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      );
    });
  }

  void showOkDialog(
      BuildContext context, String title, String message, String L, String M) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        final isDark = colorScheme.brightness == Brightness.dark;
        final dialogBackground =
            isDark ? const Color(0xFF1E293B) : Colors.white;
        final titleColor =
            isDark ? const Color(0xFFF8FAFC) : const Color(0xFF172033);
        final labelColor =
            isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B);
        final detailsBackground =
            isDark ? const Color(0xFF293548) : const Color(0xFFF3F6FA);
        final details = [
          ('Account code', message),
          ('Name', title),
          ('Ledger balance', L),
          ('Mature balance', M),
        ];

        return Dialog(
          backgroundColor: dialogBackground,
          surfaceTintColor: Colors.transparent,
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: colorScheme.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Account selected',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Your account details are ready',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: detailsBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      for (var index = 0; index < details.length; index++) ...[
                        if (index > 0)
                          Divider(
                            height: 1,
                            color: isDark
                                ? const Color(0xFF475569)
                                : const Color(0xFFE2E8F0),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  details[index].$1,
                                  style: TextStyle(
                                    color: labelColor,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  details[index].$2,
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    color: titleColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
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

  //CDBL ACKNOLEDMENT

  Widget _cdblInfoData(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _contentPanelColor(context),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Obx(() {
        if (cdblController.isLoading.value) {
          return const Padding(
            padding: EdgeInsets.all(36),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Column(
          children: [
            _contentSectionHeader(
              context,
              icon: Icons.verified_user_outlined,
              title: 'CDBL acknowledgement',
              subtitle: 'Review the information registered with CDBL',
            ),
            const SizedBox(height: 16),
            _infoSection(
              context,
              'Personal details',
              Icons.person_outline_rounded,
              _dataPersonalInfo(),
            ),
            _infoSection(
              context,
              'Short name',
              Icons.badge_outlined,
              _dataShortName(),
            ),
            _infoSection(
              context,
              'Passport & bank details',
              Icons.account_balance_outlined,
              _dataPassportInfo(),
            ),
            _infoSection(
              context,
              'Tax details',
              Icons.receipt_long_outlined,
              _dataTextDetails(),
            ),
            _infoSection(
              context,
              'Exchange details',
              Icons.candlestick_chart_outlined,
              _dataExchangeDetails(),
            ),
          ],
        );
      }),
    );
  }

  Widget _contentSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: _contentPrimaryTextColor(context),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: _contentSecondaryTextColor(context),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _emptyContentState(
    BuildContext context, {
    required IconData icon,
    required String message,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(icon, size: 38, color: _contentSecondaryTextColor(context)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: _contentSecondaryTextColor(context)),
          ),
        ],
      ),
    );
  }

  Widget _balanceBadge(
    String label,
    String amount,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: $amount',
        style: TextStyle(
          color: colorScheme.brightness == Brightness.dark
              ? const Color(0xFFCBD5E1)
              : const Color(0xFF64748B),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoSection(
    BuildContext context,
    String title,
    IconData icon,
    Widget table,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _contentPanelColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Row(
              children: [
                Icon(icon, size: 19, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: _contentPrimaryTextColor(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Theme(
            data: Theme.of(context).copyWith(
              dataTableTheme: DataTableThemeData(
                dataRowMinHeight: 44,
                dividerThickness: 0.5,
                dataRowColor:
                    WidgetStatePropertyAll(_contentPanelColor(context)),
                dataTextStyle: TextStyle(
                  color: _contentPrimaryTextColor(context),
                  fontSize: 13,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: table,
            ),
          ),
        ],
      ),
    );
  }

  Color _contentPanelColor(BuildContext context) {
    return Theme.of(context).colorScheme.brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : Colors.white;
  }

  Color _contentPrimaryTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.brightness == Brightness.dark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF172033);
  }

  Color _contentSecondaryTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.brightness == Brightness.dark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF64748B);
  }

  Widget _dataPersonalInfo() {
    return DataTable(
      columnSpacing: 16,
      headingRowHeight: 8,
      dataRowMinHeight: double.parse('32'),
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
      dataRowMinHeight: double.parse('32'),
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
      dataRowMinHeight: double.parse('32'),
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
      dataRowMinHeight: 32,
      dataRowMaxHeight: 48,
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
      dataRowMinHeight: double.parse('32'),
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

  // CDBL Payment

  Widget _appliedIpoPanel(
    BuildContext context,
    List<AppliedIpoModel> ipoList,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _contentPanelColor(context),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _contentSectionHeader(
                  context,
                  icon: Icons.receipt_long_outlined,
                  title: 'Applied IPO',
                  subtitle: 'Your IPO application history',
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${ipoList.length} ${ipoList.length == 1 ? 'application' : 'applications'}',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                horizontalMargin: 16,
                columnSpacing: 24,
                dataRowMinHeight: 48,
                headingRowHeight: 48,
                dividerThickness: 0.5,
                headingRowColor: WidgetStatePropertyAll(
                  colorScheme.primary.withValues(alpha: 0.12),
                ),
                headingTextStyle: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                dataTextStyle: TextStyle(
                  color: _contentPrimaryTextColor(context),
                  fontSize: 13,
                ),
                columns: const [
                  DataColumn(label: Text('SL')),
                  DataColumn(label: Text('APPLY DATE')),
                  DataColumn(label: Text('IPO NAME')),
                  DataColumn(label: Text('MR NO')),
                  DataColumn(label: Text('ACCOUNT')),
                  DataColumn(label: Text('RECEIVE TYPE')),
                  DataColumn(label: Text('STATUS')),
                  DataColumn(label: Text('RESULT')),
                ],
                rows: [
                  for (var index = 0; index < ipoList.length; index++)
                    DataRow(
                      color: WidgetStateProperty.resolveWith(
                        (states) => index.isEven
                            ? colorScheme.primary.withValues(alpha: 0.035)
                            : _contentPanelColor(context),
                      ),
                      cells: [
                        DataCell(Text(ipoList[index].sl)),
                        DataCell(Text(ipoList[index].applyDate)),
                        DataCell(Text(ipoList[index].ipoName)),
                        DataCell(Text(ipoList[index].mrNo)),
                        DataCell(Text(ipoList[index].acType)),
                        DataCell(Text(ipoList[index].rcvType)),
                        DataCell(Text(ipoList[index].appliedStatus)),
                        DataCell(Text(ipoList[index].ipoResult)),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /*Widget _cdblPaymentInfo() {
    cdblPaymentController.fetchPaymentInfo();
    final List<CdblPayment> cdblPaymentList = cdblPaymentController.paymentInfo;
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
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 16.0, bottom: 16.0),
              child: Text(
                'CDBL Payment Report',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 0, thickness: 1.0),
            Container(
              color: const Color(0x002ba195),
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                //itemCount: cdblPaymentController.paymentList.length,
                itemCount: cdblPaymentList.length,
                itemBuilder: (BuildContext context, int index) {
                  //final cdbl = cdblPaymentController.paymentList[index];
                  final cdbl = cdblPaymentList[index];
                  //print(cdbl.note + cdbl.date + cdbl.amount);
                  return Card(
                    color: Colors.teal[100],
                    shadowColor: Colors.teal[50],
                    child: ListTile(
                      leading: const Icon(Icons.money),
                      title: Text(
                        "${cdbl.note} ",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        cdbl.duration,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      trailing: Text(
                        '${cdbl.amount + '/-'}\n${cdbl.date}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }*/
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/constants/payment_enum.dart';
import 'package:royal_next_app/controller/cdbl_controller.dart';
import 'package:royal_next_app/controller/cdbl_payment_controller.dart';
import 'package:royal_next_app/controller/eft_status_controller.dart';
import 'package:royal_next_app/model/cbbl_payment.dart';
import 'package:royal_next_app/model/eft_status_model.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/shared/paymenr_page.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/util.dart';
import 'package:royal_next_app/widget/checkbox_list_view.dart';
import 'package:royal_next_app/widgets/items/CustomCircularProgress.dart';
import 'package:uuid/uuid.dart';

class Wallet extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final WalletSection filter;

  const Wallet({
    super.key,
    required this.navigatorKey,
    required this.filter,
  });

  @override
  State<Wallet> createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  final _listItems = <Widget>[];

  late final PaymentEnum paymentEnum = PaymentEnum.onlineDeposit;

  final EftStatusController eftStatusController =
      Get.put(EftStatusController());
  final CdblController cdblController = Get.put(CdblController());
  final CdblPaymentController cdblPaymentController =
      Get.put(CdblPaymentController());
  final GlobalKey<FormState> _formKeyCdbl = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKeyDeposit = GlobalKey<FormState>();
  var isLoading = false;
  late String amount;
  late int flag = 0;
  final EftStatusController _eftStatusController = Get.find();
  final UserCodes user = AppConstants.sharedPreference.read('selectedUser');
  //late String amount;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isValid = false;

  late List<UserCodes> codes;
  List<TextEditingController> controllers = [];

  // Persist selected indices for PayCDBL widget
  final RxSet<int> selectedIndices = <int>{}.obs;
  // Controller for Amount to Pay field
  final TextEditingController amountToPayController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    // Safely load user codes
    try {
      final userCodesData = AppConstants.sharedPreference.read('userCodes');
      if (userCodesData != null && userCodesData.toString().isNotEmpty) {
        codes = userCodesFromJson(userCodesData);
      } else {
        codes = [];
      }
      controllers = List.generate(codes.length, (_) => TextEditingController());
    } catch (e) {
      print('Error loading user codes: $e');
      codes = [];
      controllers = [];
    }

    // Fetch payment info
    cdblPaymentController.fetchPaymentInfo();
    cdblPaymentController.fetchCdblBulkReceive();

    // Fetch EFT status
    eftStatusController.fetchEftStatus();

    // Listen to amount controller changes and trigger form validation
    amountToPayController.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formKeyCdbl.currentState?.validate();
      });
    });
  }

  @override
  void dispose() {
    amountToPayController.dispose();
    for (var controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _validate() {
    if (_formKey.currentState!.validate()) {
      _isValid = true;
    } else {
      _isValid = false;
    }
  }

  Color _walletCardColor(BuildContext context) {
    return Theme.of(context).colorScheme.brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : Colors.white;
  }

  Color _walletTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.brightness == Brightness.dark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF172033);
  }

  Color _walletMutedTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.brightness == Brightness.dark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF64748B);
  }

  BoxDecoration _walletCardDecoration(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return BoxDecoration(
      color: _walletCardColor(context),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.06),
          blurRadius: 16,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  InputDecoration _walletInputDecoration({
    required BuildContext context,
    required String hint,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    return InputDecoration(
      filled: true,
      fillColor: _walletCardColor(context),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary.withValues(alpha: 0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
      hintText: hint,
      hintStyle: TextStyle(color: _walletMutedTextColor(context)),
      prefixText: '৳ ',
      prefixStyle: TextStyle(
        color: _walletTextColor(context),
        fontWeight: FontWeight.w600,
      ),
      errorMaxLines: 2,
    );
  }

  Widget _walletSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: _walletTextColor(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: _walletMutedTextColor(context),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Object>(
        stream: context
            .read<AppState>()
            .timedItem(TabItem.Wallet, const Duration(milliseconds: 200), 15),
        builder: (context, snapshot) {
          _listItems.clear();
          if (widget.filter == WalletSection.OnlineDeposite) {
            _listItems.add(_onlineDepositSection(context));

            //_listKey.currentState?.insertItem(_listItems.length - 1);
          }

          if (widget.filter == WalletSection.Withdraw) {
            _listItems.add(_withDraw(context));
            // _listKey.currentState?.insertItem(_listItems.length - 1);
          }

          if (widget.filter == WalletSection.BulkWithdraw) {
            _listItems.add(_bulkTransfer(context));
            //_listKey.currentState?.insertItem(_listItems.length - 1);
          }
          if (widget.filter == WalletSection.RequisitionsStatus) {
            _listItems.add(_eftStatusContent(eftStatusController));
            // _listKey.currentState?.insertItem(_listItems.length - 1);
          }
          if (widget.filter == WalletSection.CDBLPayment) {
            _listItems.add(_cdblPaymentInfo(context));

            //_listKey.currentState?.insertItem(_listItems.length - 1);
          }
          if (widget.filter == WalletSection.PayCDBL) {
            _listItems.add(_payCdblWidget(context));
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
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _listItems[index],
                    childCount: _listItems.length,
                  ),
                );
        });
  }

  /////////////   Start Online Deposite //////////////////
  Widget _onlineDepositSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: _walletCardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _walletSectionHeader(
              context,
              icon: Icons.account_balance_wallet_outlined,
              title: 'Online Deposit',
              subtitle: 'Add funds securely to your trading account',
            ),
            const SizedBox(height: 18),
            _depositAmountItem(context),
            const SizedBox(height: 14),
            _depositInputField(context),
            const SizedBox(height: 16),
            _submitButton(context),
          ],
        ),
      ),
    );
  }

  Widget _depositAmountItem(BuildContext context) {
    UserCodes userBlc = AppConstants.sharedPreference.read('selectedUser');
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline_rounded, color: colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${AppConstants.sharedPreference.read("selectedUserName")} '
                  '(${AppConstants.sharedPreference.read("aCode")})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _walletTextColor(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _walletBalanceTile(
                  context,
                  title: 'Ledger balance',
                  amount: userBlc.ledgerBal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _walletBalanceTile(
                  context,
                  title: 'Matured balance',
                  amount: userBlc.matureBal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: Color(0xFF9A5B00)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Need to refresh? Switch to another tab and return.',
                    style: TextStyle(
                      color: Color(0xFF704300),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _walletBalanceTile(
    BuildContext context, {
    required String title,
    required String amount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: _walletMutedTextColor(context),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          amount,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _walletTextColor(context),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _depositInputField(BuildContext context) {
    return Form(
      key: _formKeyDeposit,
      child: TextFormField(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        keyboardType: TextInputType.number,
        validator: (value) {
          final depositAmount = int.tryParse(value ?? '');
          if (depositAmount == null) {
            return 'Enter a valid deposit amount.';
          } else if (depositAmount < 10) {
            return 'Minimum deposit amount is BDT 10.';
          }
          return null;
        },
        onChanged: (value) {
          amount = value;
        },
        style: TextStyle(color: _walletTextColor(context)),
        decoration: _walletInputDecoration(
          context: context,
          hint: 'Enter deposit amount',
        ),
      ),
    );
  }

  Widget _submitButton(BuildContext context) {
    TextEditingController editingController = TextEditingController();
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: isLoading
            ? null
            : () async {
                if (paymentEnum == PaymentEnum.cdblPayment) {
                  if (_formKeyCdbl.currentState!.validate()) {
                    cdblPaymentController
                        .applyCdblBulkReceive(editingController.text);
                  }
                } else if (_formKeyDeposit.currentState!.validate()) {
                  setState(() => isLoading = true);
                  try {
                    final ip = await MyUtil().getPublicIP();
                    if (ip == null || ip.isEmpty) {
                      Get.snackbar(
                        'Unable to start payment',
                        'Could not verify your network connection. Please try again.',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: const Color(0xFFB42318),
                        colorText: Colors.white,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 14,
                      );
                      return;
                    }
                    if (!context.mounted) return;
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PaymentPage(
                          amount: amount,
                          paymentEnum: PaymentEnum.onlineDeposit,
                          ip: ip,
                          transactionId: const Uuid().v1(),
                        ),
                      ),
                    );
                  } catch (e) {
                    Get.snackbar(
                      'Unable to start payment',
                      'Something went wrong while preparing payment. Please try again.',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: const Color(0xFFB42318),
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 14,
                    );
                  } finally {
                    if (mounted) setState(() => isLoading = false);
                  }
                }
              },
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.lock_outline_rounded),
        label: Text(
          isLoading ? 'Connecting securely...' : 'Continue to secure payment',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

////////////////   End Online Deposite //////////////////

/////////////   Start Withdraw //////////////////

  Widget _withDraw(BuildContext context) {
    UserCodes userBlc = AppConstants.sharedPreference.read('selectedUser');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: _walletCardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _walletSectionHeader(
              context,
              icon: Icons.account_balance_outlined,
              title: 'Withdraw',
              subtitle: 'Transfer available funds to your bank',
            ),
            const SizedBox(height: 18),
            _buildTransferView(context),
            const SizedBox(height: 14),
            _walletBalanceTile(
              context,
              title: 'Ledger balance',
              amount: userBlc.ledgerBal,
            ),
            const SizedBox(height: 12),
            _walletBalanceTile(
              context,
              title: 'Matured balance',
              amount: userBlc.matureBal,
            ),
            const SizedBox(height: 20),
            _withdrawSubmitButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTransferView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppConstants.sharedPreference.read("selectedUserName")} '
          '(${AppConstants.sharedPreference.read("aCode")})',
          style: TextStyle(
            fontSize: 14,
            color: _walletTextColor(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Form(
          key: _formKey,
          child: TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: TextInputType.number,
            validator: (value) {
              final transferAmount = int.tryParse(value ?? '');
              if (transferAmount == null) {
                return 'Enter a valid transfer amount.';
              } else if (transferAmount < 10) {
                return 'Minimum transfer amount is BDT 10.';
              }
              return null;
            },
            onChanged: (value) {
              amount = value;
            },
            style: TextStyle(color: _walletTextColor(context)),
            decoration: _walletInputDecoration(
              context: context,
              hint: 'Enter transfer amount',
            ),
          ),
        ),
      ],
    );
  }

  Widget _withdrawSubmitButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () {
          _validate();
          if (_isValid && int.tryParse(amount) != null) {
            _eftStatusController.submitEft(
              amount,
              AppConstants.sharedPreference.read("aCode"),
            );
          }
        },
        icon: const Icon(Icons.send_rounded),
        label: const Text(
          'Submit withdrawal request',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

/////////////   End Withdraw ///////////////////

/////////////   Start Bulk Withdraw //////////////////

  Widget _bulkTransfer(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _walletSectionHeader(
          context,
          icon: Icons.account_balance_wallet_outlined,
          title: 'Bulk Withdraw',
          subtitle: 'Submit transfer requests for your accounts',
        ),
        const SizedBox(height: 16),
        if (codes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: _walletCardDecoration(context),
            child: Column(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 36,
                  color: _walletMutedTextColor(context),
                ),
                const SizedBox(height: 8),
                Text(
                  'No accounts available',
                  style: TextStyle(
                    color: _walletTextColor(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Please select an account and try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _walletMutedTextColor(context)),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: codes.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _walletCardDecoration(context),
                  child:
                      _bulkEftFord(codes[index], controllers[index], context),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _bulkEftFord(UserCodes codes, TextEditingController? controller,
      BuildContext? context) {
    if (context == null) {
      // Handle null context if necessary
      return const Text('Test');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${codes.name}(${codes.rCode})',
          style: TextStyle(
            fontSize: 15,
            color: _walletTextColor(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        _walletBalanceTile(
          context,
          title: 'Ledger balance',
          amount: codes.ledgerBal,
        ),
        const SizedBox(height: 10),
        _walletBalanceTile(
          context,
          title: 'Matured balance',
          amount: codes.matureBal,
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final transferAmount = int.tryParse(value ?? '');
                  if (transferAmount == null || transferAmount < 1) {
                    return 'Enter a valid amount.';
                  }
                  return null;
                },
                style: TextStyle(color: _walletTextColor(context)),
                decoration: _walletInputDecoration(
                  context: context,
                  hint: 'Transfer amount',
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final transferAmount = int.tryParse(controller!.text);
                  if (transferAmount == null || transferAmount < 1) {
                    final isDark = Theme.of(context).colorScheme.brightness ==
                        Brightness.dark;
                    Get.snackbar(
                      'Enter a valid amount',
                      'Please enter a transfer amount greater than zero.',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: isDark
                          ? const Color(0xFF4C1D24)
                          : const Color(0xFFFFE8E8),
                      colorText: isDark
                          ? const Color(0xFFF8FAFC)
                          : const Color(0xFF172033),
                      margin: const EdgeInsets.all(16),
                      borderRadius: 14,
                    );
                    return;
                  }
                  _eftStatusController.submitEft(
                    controller.text,
                    codes.rCode,
                  );
                },
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text(
                  'Send',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

/////////////   End Bulk Withdraw //////////////////

/////////////   Start Reqisation Status //////////////////

  Widget _eftStatusContent(EftStatusController eftStatusController) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: _walletCardDecoration(context),
        child: GetBuilder<EftStatusController>(
          init: eftStatusController,
          builder: (controller) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _walletSectionHeader(
                  context,
                  icon: Icons.receipt_long_outlined,
                  title: 'Requisitions Status',
                  subtitle: 'Track submitted and approved withdrawal requests',
                ),
                const SizedBox(height: 20),
                _statusSectionTitle(
                  context,
                  title: 'Submitted requisitions',
                  icon: Icons.schedule_rounded,
                ),
                const SizedBox(height: 10),
                controller.isLoading.value
                    ? _walletLoadingState(context)
                    : controller.status.eftSumittedRequisitions.isNotEmpty
                        ? _buildStatusFirstTable(controller)
                        : _walletEmptyState(
                            context,
                            message: 'No submitted requisitions found.',
                          ),
                const SizedBox(height: 20),
                _statusSectionTitle(
                  context,
                  title: 'Approved requisitions',
                  icon: Icons.verified_outlined,
                ),
                const SizedBox(height: 10),
                controller.isLoading.value
                    ? _walletLoadingState(context)
                    : controller.status.eftApprovedRequisitions.isNotEmpty
                        ? _buildStatusSecondTable(controller)
                        : _walletEmptyState(
                            context,
                            message: 'No approved requisitions found.',
                          ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _statusSectionTitle(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: _walletTextColor(context),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _walletEmptyState(BuildContext context, {required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.inbox_outlined, color: _walletMutedTextColor(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: _walletMutedTextColor(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _walletLoadingState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildStatusFirstTable(EftStatusController eftStatusController) {
    List<EftSumittedRequisition> list =
        eftStatusController.status.eftSumittedRequisitions;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        headingRowColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        ),
        dataRowMinHeight: 42,
        headingTextStyle: TextStyle(
          color: _walletTextColor(context),
          fontWeight: FontWeight.w700,
        ),
        dataTextStyle: TextStyle(color: _walletTextColor(context)),
        dividerThickness: 0.5,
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
            .toList(),
      ),
    );
  }

  Widget _buildStatusSecondTable(EftStatusController eftStatusController) {
    List<EftApprovedRequisition> list =
        eftStatusController.status.eftApprovedRequisitions;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 30,
        headingRowColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        ),
        dataRowMinHeight: 42,
        headingTextStyle: TextStyle(
          color: _walletTextColor(context),
          fontWeight: FontWeight.w700,
        ),
        dataTextStyle: TextStyle(color: _walletTextColor(context)),
        dividerThickness: 0.5,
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
            .toList(),
      ),
    );
  }

////////////////   End Reqisation Sattus //////////////////

////////////////   Pay CDBL Widget  //////////////////

  Widget _payCdblWidget(BuildContext context) {
    final theme = Theme.of(context);
    final checkboxTheme = theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        bodyMedium: TextStyle(color: _walletTextColor(context)),
        titleMedium: TextStyle(color: _walletTextColor(context)),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? theme.colorScheme.primary
              : _walletMutedTextColor(context),
        ),
      ),
      listTileTheme: ListTileThemeData(
        textColor: _walletTextColor(context),
        iconColor: theme.colorScheme.primary,
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: _walletCardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _walletSectionHeader(
              context,
              icon: Icons.account_balance_rounded,
              title: 'Pay CDBL',
              subtitle: 'Select accounts and review the total payment',
            ),
            const SizedBox(height: 14),
            Theme(
              data: checkboxTheme,
              child: CheckBoxInListView(amountToPayController),
            ),
            const SizedBox(height: 14),
            _cdblPaymentInputField(context),
            const SizedBox(height: 16),
            _submitButtonCDBL(context),
          ],
        ),
      ),
    );
  }

  Widget _cdblPaymentInputField(BuildContext context) {
    return Form(
      key: _formKeyCdbl,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: amountToPayController,
        builder: (context, value, child) {
          return TextFormField(
            autovalidateMode: AutovalidateMode.disabled,
            keyboardType: TextInputType.number,
            controller: amountToPayController,
            readOnly: true,
            style: TextStyle(
              color: _walletTextColor(context),
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Select at least one account to continue.';
              }
              final parsedValue = int.tryParse(val);
              if (parsedValue == null || parsedValue < 10) {
                return 'Payment amount must be at least BDT 10.';
              }
              return null;
            },
            onChanged: (val) {
              amount = val;
            },
            decoration: _walletInputDecoration(
              context: context,
              hint: 'Total amount to pay',
            ).copyWith(
              filled: true,
              prefixIcon: Icon(
                Icons.payments_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              prefixText: '৳ ',
            ),
          );
        },
      ),
    );
  }

  Widget _submitButtonCDBL(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: Obx(
        () => ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: cdblPaymentController.applyLoading.value
              ? null
              : () {
                  final amt = amountToPayController.text.trim();
                  if (_formKeyCdbl.currentState?.validate() ?? false) {
                    cdblPaymentController.applyCdblBulkReceive(amt);
                  }
                },
          icon: cdblPaymentController.applyLoading.value
              ? const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.lock_outline_rounded),
          label: Text(
            cdblPaymentController.applyLoading.value
                ? 'Preparing secure payment...'
                : 'Continue to secure payment',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

/////////////   Start CDBL PAYMENT INFO  //////////////////

  Widget _cdblPaymentInfo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: _walletCardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _walletSectionHeader(
              context,
              icon: Icons.receipt_long_rounded,
              title: 'CDBL Payment Info',
              subtitle: 'Your CDBL payment history',
            ),
            const SizedBox(height: 16),
            Obx(() {
              final List<CdblPayment> cdblPaymentList =
                  cdblPaymentController.paymentInfo;
              if (cdblPaymentController.isLoading.value) {
                return _walletLoadingState(context);
              }
              if (cdblPaymentList.isEmpty) {
                return _walletEmptyState(
                  context,
                  message: 'No CDBL payment records found.',
                );
              }
              return Column(
                children: cdblPaymentList.map((cdbl) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.payments_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cdbl.note,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _walletTextColor(context),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                cdbl.duration,
                                style: TextStyle(
                                  color: _walletMutedTextColor(context),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                cdbl.date,
                                style: TextStyle(
                                  color: _walletMutedTextColor(context),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${cdbl.amount}/-',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

////////////////   END CDBL PAYMENT  INFO//////////////////
}

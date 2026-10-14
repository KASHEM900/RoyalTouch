import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/user_selection_controller.dart';
import 'package:royal_next_app/model/user_codes_model.dart';
import 'package:royal_next_app/model/virtual_bank_account_model.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:url_launcher/url_launcher.dart';

class RclBankAccounts extends StatefulWidget {
  const RclBankAccounts({
    super.key,
    this.onClientCodeChanged,
  });

  final ValueChanged<String>? onClientCodeChanged;

  @override
  State<RclBankAccounts> createState() => _RclBankAccountsState();
}

class _RclBankAccountsState extends State<RclBankAccounts> {
  static final Uri _depositVideoUri =
      Uri.parse('https://www.youtube.com/watch?v=amFTFyR6NiA');

  late final UserSelectionController _selectionController;
  late final Worker _selectionWorker;
  List<UserCodes> _userCodes = const [];
  List<VirtualBankAccount> _activeBanks = const [];
  String _requestedClientCode = '';
  String? _errorMessage;
  bool _isLoading = true;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _selectionController = Get.find<UserSelectionController>();
    _userCodes = userCodesFromJson(
      AppConstants.sharedPreference.read('userCodes')?.toString() ?? '[]',
    );
    _selectionWorker = ever<String>(
      _selectionController.selectedUserCode,
      _loadAccounts,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final code = _selectionController.selectedUserCode.value.trim();
      _loadAccounts(
        code.isNotEmpty
            ? code
            : (AppConstants.sharedPreference.read('aCode')?.toString() ?? ''),
      );
    });
  }

  @override
  void dispose() {
    _selectionWorker.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts(String clientCode) async {
    final normalizedCode = clientCode.trim();
    final generation = ++_requestGeneration;
    if (!mounted) return;

    setState(() {
      _requestedClientCode = normalizedCode;
      _activeBanks = const [];
      _errorMessage = null;
      _isLoading = normalizedCode.isNotEmpty;
    });

    if (normalizedCode.isEmpty) {
      setState(() {
        _errorMessage = 'Select a client code to view its bank accounts.';
      });
      return;
    }

    try {
      final response = await RemoteService.fetchAccountDetails(normalizedCode);
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _activeBanks =
            response.banks.where((bank) => bank.isActive == true).toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  void _selectClientCode(String? code) {
    if (code == null || code.trim().isEmpty) return;
    final selected = _userCodes.firstWhereOrNull((user) => user.rCode == code);
    if (selected == null) return;
    AppConstants.sharedPreference.write('aCode', selected.rCode);
    AppConstants.sharedPreference.write('selectedUser', selected);
    _selectionController.updateSelectedUser(selected.name, selected.rCode);
    widget.onClientCodeChanged?.call(selected.rCode);
  }

  Future<void> _copyValue(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openDepositVideo() async {
    final launched = await launchUrl(
      _depositVideoUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the deposit video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    return Obx(() {
      final selectedCode = _selectionController.selectedUserCode.value;
      final selectedName = _selectionController.selectedUserName.value;
      final accountCode =
          selectedCode.isNotEmpty ? selectedCode : _requestedClientCode;
      final accountName = selectedName.isNotEmpty ? selectedName : 'Client';

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.16),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Deposit via Bank',
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 5,
                          children: [
                            Text(
                              'Bank account for client code',
                              style: TextStyle(
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.72),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                accountCode.isEmpty
                                    ? 'Not selected'
                                    : accountCode,
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Transfer funds to Royal Capital’s account shown below.',
                          style: TextStyle(
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.72),
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_userCodes.length > 1) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _userCodes.any((user) => user.rCode == selectedCode)
                    ? selectedCode
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Client code',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: _userCodes
                    .map(
                      (user) => DropdownMenuItem<String>(
                        value: user.rCode,
                        child: Text('${user.rCode} · ${user.name}'),
                      ),
                    )
                    .toList(growable: false),
                onChanged: _selectClientCode,
              ),
            ],
            const SizedBox(height: 14),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorMessage != null)
              _statusCard(
                context,
                icon: Icons.error_outline,
                message: _errorMessage!,
                color: colorScheme.error,
                action: TextButton(
                  onPressed: () => _loadAccounts(accountCode),
                  child: const Text('Retry'),
                ),
              )
            else if (_activeBanks.isEmpty)
              _statusCard(
                context,
                icon: Icons.account_balance_outlined,
                message:
                    'No active bank accounts are configured for this code.',
                color: colorScheme.primary,
              )
            else
              ..._activeBanks.map(
                (bank) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _bankCard(context, bank, isDark),
                ),
              ),
            const SizedBox(height: 4),
            _videoCard(context, accountName),
          ],
        ),
      );
    });
  }

  Widget _bankCard(
    BuildContext context,
    VirtualBankAccount bank,
    bool isDark,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final isStandardChartered =
        bank.bankName.toUpperCase().contains('STANDARD CHARTERED');
    final isEasternBank = bank.bankName.toUpperCase().contains('EASTERN BANK');
    final String? logo = isStandardChartered
        ? 'assets/images/standard-chartered.png'
        : isEasternBank
            ? 'assets/images/ebl.png'
            : null;
    final gradientColors = isEasternBank
        ? const [Color(0xFFFDE047), Color(0xFFF59E0B)]
        : const [Color(0xFF0F766E), Color(0xFF155E91)];
    final bankHeaderTextColor =
        isEasternBank ? const Color(0xFF422006) : Colors.white;
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final labelColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final detailBackground =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final detailValueColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: isDark ? 0.18 : 0.12),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: logo == null
                          ? const Icon(
                              Icons.account_balance,
                              color: Color(0xFF0F766E),
                            )
                          : Image.asset(
                              logo,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.account_balance,
                                color: Color(0xFF0F766E),
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bank.bankName,
                            style: TextStyle(
                              color: bankHeaderTextColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            bank.accountHolderName,
                            style: TextStyle(
                              color:
                                  bankHeaderTextColor.withValues(alpha: 0.72),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: bankHeaderTextColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: bankHeaderTextColor.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: bankHeaderTextColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'ACTIVE',
                            style: TextStyle(
                              color: bankHeaderTextColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  decoration: BoxDecoration(
                    color: bankHeaderTextColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: bankHeaderTextColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ACCOUNT NUMBER',
                              style: TextStyle(
                                color: bankHeaderTextColor.withValues(
                                  alpha: 0.72,
                                ),
                                fontSize: 9,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            SelectableText(
                              bank.accountNumber,
                              style: TextStyle(
                                color: bankHeaderTextColor,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _copyButton(
                        context,
                        'Account number',
                        bank.accountNumber,
                        light: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _detailTile(
                  context,
                  icon: Icons.person_outline_rounded,
                  label: 'ACCOUNT NAME',
                  value: bank.accountHolderName,
                  labelColor: labelColor,
                  tileColor: detailBackground,
                  valueColor: detailValueColor,
                  onCopy: () =>
                      _copyValue('Account name', bank.accountHolderName),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _detailTile(
                        context,
                        icon: Icons.account_balance_outlined,
                        label: 'BANK',
                        value: bank.bankName,
                        labelColor: labelColor,
                        tileColor: detailBackground,
                        valueColor: detailValueColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _detailTile(
                        context,
                        icon: Icons.location_on_outlined,
                        label: 'BRANCH',
                        value: bank.branch,
                        labelColor: labelColor,
                        tileColor: detailBackground,
                        valueColor: detailValueColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _detailTile(
                  context,
                  icon: Icons.route_outlined,
                  label: 'ROUTING NUMBER',
                  value: bank.routingNo,
                  labelColor: labelColor,
                  tileColor: detailBackground,
                  valueColor: detailValueColor,
                  onCopy: () => _copyValue('Routing number', bank.routingNo),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            decoration: BoxDecoration(
              color:
                  gradientColors.first.withValues(alpha: isDark ? 0.12 : 0.07),
              border: Border(
                top: BorderSide(
                  color: gradientColors.first.withValues(alpha: 0.14),
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: gradientColors.first,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Use these details when making your bank transfer.',
                    style: TextStyle(
                      color: labelColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

  Widget _detailTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color labelColor,
    required Color tileColor,
    required Color valueColor,
    VoidCallback? onCopy,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: colorScheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 9,
                    letterSpacing: 0.7,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null) ...[
            IconButton.filledTonal(
              visualDensity: VisualDensity.compact,
              tooltip: 'Copy $label',
              onPressed: onCopy,
              icon: const Icon(
                Icons.copy_rounded,
                size: 15,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _copyButton(
    BuildContext context,
    String label,
    String value, {
    bool light = false,
  }) {
    return TextButton.icon(
      onPressed: () => _copyValue(label, value),
      style: TextButton.styleFrom(
        foregroundColor: light ? const Color(0xFF0F766E) : null,
        backgroundColor: light ? Colors.white : null,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: const Icon(Icons.copy_rounded, size: 14),
      label: const Text('Copy', style: TextStyle(fontSize: 11)),
    );
  }

  Widget _statusCard(
    BuildContext context, {
    required IconData icon,
    required String message,
    required Color color,
    Widget? action,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
          if (action != null) action,
        ],
      ),
    );
  }

  Widget _videoCard(BuildContext context, String accountName) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How to Deposit via Bank',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Watch the video to learn how to transfer money through your bank.',
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _openDepositVideo,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  alignment: Alignment.center,
                  children: [
                    Image.network(
                      'https://img.youtube.com/vi/amFTFyR6NiA/hqdefault.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFF172033),
                        child: Center(
                          child: Icon(
                            Icons.account_balance,
                            color: Colors.white54,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                    ColoredBox(color: Colors.black.withValues(alpha: 0.2)),
                    const Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          TextButton.icon(
            onPressed: _openDepositVideo,
            icon: const Icon(Icons.open_in_new_rounded, size: 17),
            label: Text('Watch deposit tutorial for $accountName'),
          ),
        ],
      ),
    );
  }
}

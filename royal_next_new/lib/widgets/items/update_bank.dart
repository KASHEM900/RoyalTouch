import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/bo_acHolder_bank_controller.dart';
import 'package:royal_next_app/controller/information_update_controller.dart';
import 'package:royal_next_app/widgets/items/update_request_availability.dart';

class UpdateBank extends StatefulWidget {
  const UpdateBank({super.key});

  @override
  State<UpdateBank> createState() => _UpdateBankState();
}

class _UpdateBankState extends State<UpdateBank> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _otpController = TextEditingController();
  final _imagePicker = ImagePicker();
  late final BOAcHolderBankController _bankController;
  late final InformationUpdateController _informationController;

  String? _bankName;
  String? _district;
  String? _branchName;
  String? _routingNumber;
  String? _otpClientCode;
  File? _bankProof;

  @override
  void initState() {
    super.initState();
    _bankController = Get.isRegistered<BOAcHolderBankController>()
        ? Get.find<BOAcHolderBankController>()
        : Get.put(BOAcHolderBankController());
    _informationController = Get.isRegistered<InformationUpdateController>()
        ? Get.find<InformationUpdateController>()
        : Get.put(InformationUpdateController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _informationController.checkUpdateRequest(
        clientCode: _clientCode,
        section: 'Bank',
      );
    });
    if (_bankController.bankList.isEmpty) {
      _bankController.fetchBankList();
    }
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  String get _clientCode {
    final selectedCode =
        AppConstants.sharedPreference.read('selectedUserCode')?.toString();
    final accountCode = AppConstants.sharedPreference.read('aCode')?.toString();
    return (selectedCode == null || selectedCode.trim().isEmpty)
        ? (accountCode ?? '').trim()
        : selectedCode.trim();
  }

  InputDecoration _decoration(
    BuildContext context,
    String label,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final outline = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary),
      filled: true,
      fillColor: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    );
  }

  Future<void> _selectProofImage() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1600,
    );
    if (image == null) return;

    final file = File(image.path);
    final extension = image.path.split('.').last.toLowerCase();
    if (extension != 'jpg' && extension != 'jpeg') {
      _informationController.bankErrorMessage.value =
          'Please choose a JPG or JPEG bank document.';
      return;
    }
    if (await file.length() > 300 * 1024) {
      _informationController.bankErrorMessage.value =
          'The image must be 300 KB or smaller. Please choose a smaller image.';
      return;
    }

    setState(() => _bankProof = file);
    _informationController.bankErrorMessage.value = '';
  }

  Future<void> _requestOTP() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_clientCode.isEmpty) {
      _informationController.bankErrorMessage.value =
          'Select a trading account before requesting an OTP.';
      return;
    }
    if (_bankProof == null) {
      _informationController.bankErrorMessage.value =
          'Please attach a JPG/JPEG bank document (up to 300 KB).';
      return;
    }

    final requestedClientCode = _clientCode;
    final sent = await _informationController.requestBankOTP(
      clientCode: requestedClientCode,
      bankName: _bankName!,
      district: _district!,
      branchName: _branchName!,
      accountNumber: _accountNumberController.text.trim(),
      routingNumber: _routingNumber!,
      imagePath: _bankProof!.path,
    );
    if (sent) {
      _otpClientCode = requestedClientCode;
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      _informationController.bankErrorMessage.value =
          'Enter the verification code.';
      return;
    }
    final clientCode = _otpClientCode ?? _clientCode;
    if (clientCode.isEmpty) {
      _informationController.bankErrorMessage.value =
          'Select a trading account before verifying the OTP.';
      return;
    }

    await _informationController.verifyBankOTP(
      clientCode: clientCode,
      otp: _otpController.text.trim(),
    );
  }

  Widget _dropdown({
    required BuildContext context,
    required String label,
    required IconData icon,
    required List<String> items,
    required String? value,
    required ValueChanged<String?>? onChanged,
    String? Function(String?)? validator,
    bool isLoading = false,
  }) {
    final validValue = items.contains(value) ? value : null;
    return DropdownButtonFormField<String>(
      value: validValue,
      isExpanded: true,
      dropdownColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E293B)
          : Colors.white,
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF172033),
      ),
      decoration: _decoration(context, label, icon),
      items: items
          .map((item) => DropdownMenuItem<String>(
                value: item,
                child: Text(item, overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged: isLoading ? null : onChanged,
      validator: validator,
    );
  }

  Widget _proofPicker(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: _selectProofImage,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _bankProof == null
                ? (isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
                : primary.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            if (_bankProof == null)
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.upload_file_rounded, color: primary),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _bankProof!,
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _bankProof == null
                        ? 'Upload Bank Certificate / Cheque Leaf'
                        : 'Bank document attached',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF172033),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bank statement / cheque · JPG/JPEG · Max 300 KB',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFCBD5E1) : Colors.blueGrey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              _bankProof == null
                  ? Icons.add_circle_outline_rounded
                  : Icons.check_circle_rounded,
              color: primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageCard(String message, {required bool isError}) {
    final color = isError ? const Color(0xFFDC2626) : const Color(0xFF15803D);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final titleColor = isDark ? Colors.white : const Color(0xFF172033);
    final mutedColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B);

    return Obx(() {
      final isComplete = _informationController.bankRequestSubmitted.value;
      final canSubmitUpdate = _informationController.canSubmitUpdateRequest(
        clientCode: _clientCode,
        section: 'Bank',
      );
      final bankItems = _bankController.bankList.toList();
      final districtItems = _bankController.districtList.toList();
      final branchItems = _bankController.branchList.toList();
      final routingItems = _bankController.routingList.toList();

      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: primary.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.14 : 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(Icons.account_balance_outlined,
                      color: primary, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bank Update',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Update your registered bank account details',
                        style: TextStyle(color: mutedColor, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.account_circle_outlined, size: 18, color: primary),
                  const SizedBox(width: 8),
                  Text(
                    'Client Code: ${(_otpClientCode ?? _clientCode).isEmpty ? 'Not selected' : (_otpClientCode ?? _clientCode)}',
                    style: TextStyle(
                      color: titleColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (isComplete) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: Color(0xFF16A34A), size: 42),
                    const SizedBox(height: 10),
                    Text(
                      _informationController.bankStatusMessage.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: titleColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 18),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _dropdown(
                      context: context,
                      label: 'Name of Bank',
                      icon: Icons.account_balance_outlined,
                      items: bankItems,
                      value: _bankName,
                      isLoading: _bankController.isLoading.value,
                      validator: (value) =>
                          value == null ? 'Select a bank' : null,
                      onChanged: (value) async {
                        setState(() {
                          _bankName = value;
                          _district = null;
                          _branchName = null;
                          _routingNumber = null;
                          _bankController.districtList.clear();
                          _bankController.branchList.clear();
                          _bankController.routingList.clear();
                        });
                        if (value != null) {
                          await _bankController.fetchDistrictList(value);
                        }
                      },
                    ),
                    if (_bankController.bankList.isEmpty &&
                        !_bankController.isLoading.value) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _bankController.fetchBankList,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry loading banks'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _dropdown(
                      context: context,
                      label: 'District',
                      icon: Icons.map_outlined,
                      items: districtItems,
                      value: _district,
                      isLoading: _bankController.isDistrictLoading.value,
                      validator: (value) =>
                          value == null ? 'Select a district' : null,
                      onChanged: _bankName == null
                          ? null
                          : (value) async {
                              setState(() {
                                _district = value;
                                _branchName = null;
                                _routingNumber = null;
                                _bankController.branchList.clear();
                                _bankController.routingList.clear();
                              });
                              if (value != null) {
                                await _bankController.fetchBranchList(
                                    _bankName!, value);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    _dropdown(
                      context: context,
                      label: 'Branch Name',
                      icon: Icons.location_city_outlined,
                      items: branchItems,
                      value: _branchName,
                      isLoading: _bankController.isBranchLoading.value,
                      validator: (value) =>
                          value == null ? 'Select a branch' : null,
                      onChanged: _bankName == null || _district == null
                          ? null
                          : (value) async {
                              setState(() {
                                _branchName = value;
                                _routingNumber = null;
                                _bankController.routingList.clear();
                              });
                              if (value != null) {
                                await _bankController.fetchRoutingList(
                                    _bankName!, _district!, value);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    _dropdown(
                      context: context,
                      label: 'Routing Number',
                      icon: Icons.route_outlined,
                      items: routingItems,
                      value: _routingNumber,
                      isLoading: _bankController.isRoutingLoading.value,
                      validator: (value) =>
                          value == null ? 'Select a routing number' : null,
                      onChanged: (value) =>
                          setState(() => _routingNumber = value),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _accountNumberController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'Bank Account Number',
                        Icons.credit_card_outlined,
                      ),
                      validator: (value) {
                        final accountNumber = value?.trim() ?? '';
                        if (accountNumber.isEmpty) {
                          return 'Bank account number is required';
                        }
                        if (!RegExp(r'^\d{13,}$').hasMatch(accountNumber)) {
                          return 'Enter a valid account number (minimum 13 digits)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    _proofPicker(context),
                  ],
                ),
              ),
              if (_informationController.bankOtpRequested.value) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: TextStyle(color: titleColor),
                  decoration: _decoration(
                    context,
                    '6-digit verification code',
                    Icons.verified_user_outlined,
                  ).copyWith(counterText: ''),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Enter the code sent to your registered mobile/email.',
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                ),
              ],
              if (_informationController.bankErrorMessage.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                _messageCard(_informationController.bankErrorMessage.value,
                    isError: true),
              ],
              if (_informationController.bankStatusMessage.value.isNotEmpty &&
                  _informationController.bankOtpRequested.value) ...[
                const SizedBox(height: 10),
                _messageCard(_informationController.bankStatusMessage.value,
                    isError: false),
              ],
              UpdateRequestAvailability(
                controller: _informationController,
                clientCode: _clientCode,
                section: 'Bank',
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _informationController.bankIsLoading.value ||
                          !canSubmitUpdate
                      ? null
                      : (_informationController.bankOtpRequested.value
                          ? _verifyOTP
                          : _requestOTP),
                  icon: _informationController.bankIsLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_informationController.bankOtpRequested.value
                          ? Icons.verified_rounded
                          : Icons.mark_email_read_outlined),
                  label: Text(
                    _informationController.bankIsLoading.value
                        ? 'Please wait...'
                        : (_informationController.bankOtpRequested.value
                            ? 'Verify OTP & Submit'
                            : 'Request OTP'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

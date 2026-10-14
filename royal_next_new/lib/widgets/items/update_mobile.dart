import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/information_update_controller.dart';
import 'package:royal_next_app/widgets/items/update_request_availability.dart';

class UpdateMobile extends StatefulWidget {
  const UpdateMobile({super.key});

  @override
  State<UpdateMobile> createState() => _UpdateMobileState();
}

class _UpdateMobileState extends State<UpdateMobile> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _confirmMobileController = TextEditingController();
  final _otpController = TextEditingController();
  late final InformationUpdateController _controller;
  String? _otpClientCode;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<InformationUpdateController>()
        ? Get.find<InformationUpdateController>()
        : Get.put(InformationUpdateController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.checkUpdateRequest(
        clientCode: _clientCode,
        section: 'Mobile',
      );
    });
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _confirmMobileController.dispose();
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
    final outline =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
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

  String? _validateMobile(String? value) {
    final mobile = value?.trim() ?? '';
    if (mobile.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^\d{11}$').hasMatch(mobile)) {
      return 'Enter an 11-digit mobile number';
    }
    return null;
  }

  Future<void> _requestOTP() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_clientCode.isEmpty) {
      _controller.mobileErrorMessage.value =
          'Select a trading account before requesting an OTP.';
      return;
    }

    final requestedClientCode = _clientCode;
    final sent = await _controller.requestMobileOTP(
      clientCode: requestedClientCode,
      newMobile: _mobileController.text.trim(),
      confirmMobile: _confirmMobileController.text.trim(),
    );
    if (sent) {
      _otpClientCode = requestedClientCode;
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      _controller.mobileErrorMessage.value = 'Enter the verification code.';
      return;
    }
    final clientCode = _otpClientCode ?? _clientCode;
    if (clientCode.isEmpty) {
      _controller.mobileErrorMessage.value =
          'Select a trading account before verifying the OTP.';
      return;
    }

    await _controller.verifyMobileOTP(
      clientCode: clientCode,
      otp: _otpController.text.trim(),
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
      final isComplete = _controller.mobileRequestSubmitted.value;
      final canSubmitUpdate = _controller.canSubmitUpdateRequest(
        clientCode: _clientCode,
        section: 'Mobile',
      );
      final accountCode = _otpClientCode ?? _clientCode;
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
                  child: Icon(Icons.phone_android_rounded,
                      color: primary, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mobile Update',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Change the mobile number registered to your account',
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
                  Icon(Icons.account_circle_outlined,
                      size: 18, color: primary),
                  const SizedBox(width: 8),
                  Text(
                    'Client Code: ${accountCode.isEmpty ? 'Not selected' : accountCode}',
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
                      _controller.mobileStatusMessage.value,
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
                    TextFormField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'New mobile number',
                        Icons.phone_iphone_outlined,
                      ),
                      validator: _validateMobile,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmMobileController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'Confirm new mobile number',
                        Icons.phone_enabled_outlined,
                      ),
                      validator: (value) {
                        final validation = _validateMobile(value);
                        if (validation != null) return validation;
                        if (value!.trim() != _mobileController.text.trim()) {
                          return 'Mobile numbers do not match';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              if (_controller.mobileOtpRequested.value) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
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
                    'Enter the code sent to your currently registered mobile/email.',
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                ),
              ],
              if (_controller.mobileErrorMessage.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                _messageCard(
                  _controller.mobileErrorMessage.value,
                  isError: true,
                ),
              ],
              if (_controller.mobileStatusMessage.value.isNotEmpty &&
                  _controller.mobileOtpRequested.value) ...[
                const SizedBox(height: 10),
                _messageCard(
                  _controller.mobileStatusMessage.value,
                  isError: false,
                ),
              ],
              UpdateRequestAvailability(
                controller: _controller,
                clientCode: _clientCode,
                section: 'Mobile',
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _controller.mobileIsLoading.value ||
                          !canSubmitUpdate
                      ? null
                      : (_controller.mobileOtpRequested.value
                          ? _verifyOTP
                          : _requestOTP),
                  icon: _controller.mobileIsLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_controller.mobileOtpRequested.value
                          ? Icons.verified_rounded
                          : Icons.mark_email_read_outlined),
                  label: Text(
                    _controller.mobileIsLoading.value
                        ? 'Please wait...'
                        : (_controller.mobileOtpRequested.value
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/information_update_controller.dart';
import 'package:royal_next_app/widgets/items/update_request_availability.dart';

class UpdateEmail extends StatefulWidget {
  const UpdateEmail({super.key});

  @override
  State<UpdateEmail> createState() => _UpdateEmailState();
}

class _UpdateEmailState extends State<UpdateEmail> {
  final _formKey = GlobalKey<FormState>();
  final _oldEmailController = TextEditingController();
  final _newEmailController = TextEditingController();
  final _confirmEmailController = TextEditingController();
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
        section: 'Email',
      );
    });
  }

  @override
  void dispose() {
    _oldEmailController.dispose();
    _newEmailController.dispose();
    _confirmEmailController.dispose();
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

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email address is required';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  Future<void> _requestOTP() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_clientCode.isEmpty) {
      _controller.emailErrorMessage.value =
          'Select a trading account before requesting an OTP.';
      return;
    }

    final requestedClientCode = _clientCode;
    final sent = await _controller.requestEmailOTP(
      clientCode: requestedClientCode,
      oldEmail: _oldEmailController.text.trim(),
      newEmail: _newEmailController.text.trim(),
      confirmEmail: _confirmEmailController.text.trim(),
    );
    if (sent) {
      _otpClientCode = requestedClientCode;
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      _controller.emailErrorMessage.value = 'Enter the verification code.';
      return;
    }
    final clientCode = _otpClientCode ?? _clientCode;
    if (clientCode.isEmpty) {
      _controller.emailErrorMessage.value =
          'Select a trading account before verifying the OTP.';
      return;
    }

    await _controller.verifyEmailOTP(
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
      final isComplete = _controller.emailRequestSubmitted.value;
      final canSubmitUpdate = _controller.canSubmitUpdateRequest(
        clientCode: _clientCode,
        section: 'Email',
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
                  child: Icon(Icons.alternate_email_rounded,
                      color: primary, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Email Update',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Request a change to your registered email address',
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
                      _controller.emailStatusMessage.value,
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
                      controller: _oldEmailController,
                      keyboardType: TextInputType.emailAddress,
                      textCapitalization: TextCapitalization.none,
                      autocorrect: false,
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'Current email address',
                        Icons.email_outlined,
                      ),
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _newEmailController,
                      keyboardType: TextInputType.emailAddress,
                      textCapitalization: TextCapitalization.none,
                      autocorrect: false,
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'New email address',
                        Icons.mark_email_unread_outlined,
                      ),
                      validator: (value) {
                        final validation = _validateEmail(value);
                        if (validation != null) return validation;
                        if (value!.trim().toLowerCase() ==
                            _oldEmailController.text.trim().toLowerCase()) {
                          return 'New email must differ from the current email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmEmailController,
                      keyboardType: TextInputType.emailAddress,
                      textCapitalization: TextCapitalization.none,
                      autocorrect: false,
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'Confirm new email address',
                        Icons.mark_email_read_outlined,
                      ),
                      validator: (value) {
                        final validation = _validateEmail(value);
                        if (validation != null) return validation;
                        if (value!.trim().toLowerCase() !=
                            _newEmailController.text.trim().toLowerCase()) {
                          return 'Email addresses do not match';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              if (_controller.emailOtpRequested.value) ...[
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
                    'Enter the code sent to your currently registered mobile/email.',
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                ),
              ],
              if (_controller.emailErrorMessage.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                _messageCard(
                  _controller.emailErrorMessage.value,
                  isError: true,
                ),
              ],
              if (_controller.emailStatusMessage.value.isNotEmpty &&
                  _controller.emailOtpRequested.value) ...[
                const SizedBox(height: 10),
                _messageCard(
                  _controller.emailStatusMessage.value,
                  isError: false,
                ),
              ],
              UpdateRequestAvailability(
                controller: _controller,
                clientCode: _clientCode,
                section: 'Email',
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _controller.emailIsLoading.value ||
                          !canSubmitUpdate
                      ? null
                      : (_controller.emailOtpRequested.value
                          ? _verifyOTP
                          : _requestOTP),
                  icon: _controller.emailIsLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_controller.emailOtpRequested.value
                          ? Icons.verified_rounded
                          : Icons.mark_email_read_outlined),
                  label: Text(
                    _controller.emailIsLoading.value
                        ? 'Please wait...'
                        : (_controller.emailOtpRequested.value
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

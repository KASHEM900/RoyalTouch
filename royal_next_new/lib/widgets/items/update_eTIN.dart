import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/information_update_controller.dart';
import 'package:royal_next_app/widgets/items/update_request_availability.dart';

class UpdateETIN extends StatefulWidget {
  const UpdateETIN({super.key});

  @override
  State<UpdateETIN> createState() => _UpdateETINState();
}

class _UpdateETINState extends State<UpdateETIN> {
  final _formKey = GlobalKey<FormState>();
  final _tinController = TextEditingController();
  final _confirmTinController = TextEditingController();
  final _otpController = TextEditingController();
  final _imagePicker = ImagePicker();
  late final InformationUpdateController _controller;
  File? _tinDocument;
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
        section: 'TIN',
      );
    });
  }

  @override
  void dispose() {
    _tinController.dispose();
    _confirmTinController.dispose();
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

  String? _validateTIN(String? value) {
    final tin = value?.trim() ?? '';
    if (tin.isEmpty) return 'E-TIN number is required';
    if (!RegExp(r'^\d{12}$').hasMatch(tin)) {
      return 'E-TIN number must be exactly 12 digits';
    }
    return null;
  }

  Future<void> _selectTINDocument() async {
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
      _controller.etinErrorMessage.value =
          'Please choose a JPG or JPEG E-TIN document.';
      return;
    }
    if (await file.length() > 300 * 1024) {
      _controller.etinErrorMessage.value =
          'The image must be 300 KB or smaller. Please choose a smaller image.';
      return;
    }

    setState(() => _tinDocument = file);
    _controller.etinErrorMessage.value = '';
  }

  Future<void> _requestOTP() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_clientCode.isEmpty) {
      _controller.etinErrorMessage.value =
          'Select a trading account before requesting an OTP.';
      return;
    }
    if (_tinDocument == null) {
      _controller.etinErrorMessage.value =
          'Please attach a JPG/JPEG E-TIN document (up to 300 KB).';
      return;
    }

    final requestedClientCode = _clientCode;
    final sent = await _controller.requestETINOTP(
      clientCode: requestedClientCode,
      newTIN: _tinController.text.trim(),
      confirmTIN: _confirmTinController.text.trim(),
      imagePath: _tinDocument!.path,
    );
    if (sent) {
      _otpClientCode = requestedClientCode;
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      _controller.etinErrorMessage.value = 'Enter the verification code.';
      return;
    }
    final clientCode = _otpClientCode ?? _clientCode;
    if (clientCode.isEmpty) {
      _controller.etinErrorMessage.value =
          'Select a trading account before verifying the OTP.';
      return;
    }

    await _controller.verifyETINOTP(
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

  Widget _documentPicker(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: _selectTINDocument,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _tinDocument == null
                ? (isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
                : primary.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            if (_tinDocument == null)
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
                  _tinDocument!,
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
                    _tinDocument == null
                        ? 'Upload E-TIN certificate'
                        : 'E-TIN document attached',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF172033),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'JPG/JPEG only · Maximum 300 KB',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFCBD5E1) : Colors.blueGrey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              _tinDocument == null
                  ? Icons.add_circle_outline_rounded
                  : Icons.check_circle_rounded,
              color: primary,
            ),
          ],
        ),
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
      final isComplete = _controller.etinRequestSubmitted.value;
      final canSubmitUpdate = _controller.canSubmitUpdateRequest(
        clientCode: _clientCode,
        section: 'TIN',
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
                  child: Icon(Icons.numbers_rounded, color: primary, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'E-TIN Update',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Submit a request to update your tax identification number',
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
                      _controller.etinStatusMessage.value,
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
                      controller: _tinController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(12),
                      ],
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'New E-TIN number',
                        Icons.numbers_rounded,
                      ),
                      validator: _validateTIN,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmTinController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(12),
                      ],
                      style: TextStyle(color: titleColor),
                      decoration: _decoration(
                        context,
                        'Confirm E-TIN number',
                        Icons.verified_outlined,
                      ),
                      validator: (value) {
                        final validation = _validateTIN(value);
                        if (validation != null) return validation;
                        if (value!.trim() != _tinController.text.trim()) {
                          return 'E-TIN numbers do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    _documentPicker(context),
                  ],
                ),
              ),
              if (_controller.etinOtpRequested.value) ...[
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
                    'Enter the code sent to your registered mobile/email.',
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                ),
              ],
              if (_controller.etinErrorMessage.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                _messageCard(
                  _controller.etinErrorMessage.value,
                  isError: true,
                ),
              ],
              if (_controller.etinStatusMessage.value.isNotEmpty &&
                  _controller.etinOtpRequested.value) ...[
                const SizedBox(height: 10),
                _messageCard(
                  _controller.etinStatusMessage.value,
                  isError: false,
                ),
              ],
              UpdateRequestAvailability(
                controller: _controller,
                clientCode: _clientCode,
                section: 'TIN',
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _controller.etinIsLoading.value || !canSubmitUpdate
                      ? null
                      : (_controller.etinOtpRequested.value
                          ? _verifyOTP
                          : _requestOTP),
                  icon: _controller.etinIsLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_controller.etinOtpRequested.value
                          ? Icons.verified_rounded
                          : Icons.mark_email_read_outlined),
                  label: Text(
                    _controller.etinIsLoading.value
                        ? 'Please wait...'
                        : (_controller.etinOtpRequested.value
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

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/information_update_controller.dart';
import 'package:royal_next_app/widgets/items/update_request_availability.dart';

class AddressUpdate extends StatefulWidget {
  const AddressUpdate();

  @override
  State<AddressUpdate> createState() => _AddressUpdateState();
}

class _AddressUpdateState extends State<AddressUpdate> {
  final _formKey = GlobalKey<FormState>();
  final _countryController = TextEditingController(text: 'Bangladesh');
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _addressController = TextEditingController();
  final _otpController = TextEditingController();
  final _imagePicker = ImagePicker();
  late final InformationUpdateController _controller;
  File? _addressProof;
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
        section: 'Address',
      );
    });
  }

  @override
  void dispose() {
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    _addressController.dispose();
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

  Future<void> _selectAddressProof() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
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
      ),
    );
    if (source == null) return;

    final pickedImage = await _imagePicker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1600,
    );
    if (pickedImage == null) return;

    final file = File(pickedImage.path);
    final extension = pickedImage.path.split('.').last.toLowerCase();
    final fileSize = await file.length();
    if (extension != 'jpg' && extension != 'jpeg') {
      _controller.errorMessage.value =
          'Please choose a JPG or JPEG address proof image.';
      return;
    }
    if (fileSize > 300 * 1024) {
      _controller.errorMessage.value =
          'The image must be 300 KB or smaller. Please choose a smaller image.';
      return;
    }

    setState(() => _addressProof = file);
    _controller.errorMessage.value = '';
  }

  Future<void> _requestOTP() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_clientCode.isEmpty) {
      _controller.errorMessage.value =
          'Select a trading account before requesting an OTP.';
      return;
    }
    if (_addressProof == null) {
      _controller.errorMessage.value =
          'Please attach a JPG/JPEG address proof image (up to 300 KB).';
      return;
    }

    final requestedClientCode = _clientCode;
    final sent = await _controller.requestAddressOTP(
      clientCode: requestedClientCode,
      country: _countryController.text.trim(),
      state: _stateController.text.trim(),
      city: _cityController.text.trim(),
      zipCode: _zipCodeController.text.trim(),
      address: _addressController.text.trim(),
      imagePath: _addressProof!.path,
    );
    if (sent) {
      _otpClientCode = requestedClientCode;
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      _controller.errorMessage.value = 'Enter the verification code.';
      return;
    }
    if (_clientCode.isEmpty) {
      _controller.errorMessage.value =
          'Select a trading account before verifying the OTP.';
      return;
    }

    await _controller.verifyAddressOTP(
      clientCode: _otpClientCode ?? _clientCode,
      otp: _otpController.text.trim(),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context,
    String label,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary),
      filled: true,
      fillColor: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    );
  }

  Widget _addressField(
    BuildContext context, {
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.words,
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF172033),
      ),
      decoration: _inputDecoration(context, label, icon),
      validator: (value) =>
          value == null || value.trim().isEmpty ? '$label is required' : null,
    );
  }

  Widget _buildAddressProofCard(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: _selectAddressProof,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _addressProof == null
                ? (isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
                : primary.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            if (_addressProof == null)
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.add_a_photo_outlined, color: primary),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _addressProof!,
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
                    _addressProof == null
                        ? 'Upload Utility Bill'
                        : 'Address proof attached',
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
              _addressProof == null
                  ? Icons.upload_file_rounded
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
      final isComplete = _controller.requestSubmitted.value;
      final canSubmitUpdate = _controller.canSubmitUpdateRequest(
        clientCode: _clientCode,
        section: 'Address',
      );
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
                  child:
                      Icon(Icons.home_work_outlined, color: primary, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Address Update',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Request a change to your registered address',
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
                      _controller.statusMessage.value,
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
                    _addressField(
                      context,
                      label: 'Country',
                      icon: Icons.public_outlined,
                      controller: _countryController,
                    ),
                    const SizedBox(height: 12),
                    _addressField(
                      context,
                      label: 'State / Division',
                      icon: Icons.map_outlined,
                      controller: _stateController,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _addressField(
                            context,
                            label: 'City',
                            icon: Icons.location_city_outlined,
                            controller: _cityController,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _addressField(
                            context,
                            label: 'Zip Code',
                            icon: Icons.markunread_mailbox_outlined,
                            controller: _zipCodeController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _addressField(
                      context,
                      label: 'Full Address',
                      icon: Icons.location_on_outlined,
                      controller: _addressController,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    _buildAddressProofCard(context),
                  ],
                ),
              ),
              if (_controller.otpRequested.value) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: TextStyle(color: titleColor),
                  decoration: _inputDecoration(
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
              if (_controller.errorMessage.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Color(0xFFDC2626), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _controller.errorMessage.value,
                          style: const TextStyle(
                            color: Color(0xFFDC2626),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_controller.statusMessage.value.isNotEmpty &&
                  _controller.otpRequested.value) ...[
                const SizedBox(height: 10),
                Text(
                  _controller.statusMessage.value,
                  style: const TextStyle(
                    color: Color(0xFF15803D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              UpdateRequestAvailability(
                controller: _controller,
                clientCode: _clientCode,
                section: 'Address',
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _controller.isLoading.value || !canSubmitUpdate
                      ? null
                      : (_controller.otpRequested.value
                          ? _verifyOTP
                          : _requestOTP),
                  icon: _controller.isLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_controller.otpRequested.value
                          ? Icons.verified_rounded
                          : Icons.mark_email_read_outlined),
                  label: Text(
                    _controller.isLoading.value
                        ? 'Please wait...'
                        : (_controller.otpRequested.value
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

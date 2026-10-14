import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/information_update_controller.dart';
import 'package:royal_next_app/model/nominee_update_model.dart';
import 'package:royal_next_app/widgets/items/update_request_availability.dart';

enum _NomineeDocument {
  image('Nominee Image', Icons.person_outline_rounded),
  nidFront('NID Front / DOB Certificate', Icons.badge_outlined),
  nidBack('NID Back', Icons.credit_card_outlined),
  signature('Signature', Icons.draw_outlined);

  const _NomineeDocument(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _NomineeEntry {
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final relationshipController = TextEditingController();
  final percentageController = TextEditingController();
  final documents = <_NomineeDocument, File?>{
    for (final document in _NomineeDocument.values) document: null,
  };

  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    relationshipController.dispose();
    percentageController.dispose();
  }
}

class UpdateNominee extends StatefulWidget {
  const UpdateNominee({super.key});

  @override
  State<UpdateNominee> createState() => _UpdateNomineeState();
}

class _UpdateNomineeState extends State<UpdateNominee> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _imagePicker = ImagePicker();
  final List<_NomineeEntry> _nominees = [_NomineeEntry()];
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
        section: 'Nominee',
      );
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    for (final nominee in _nominees) {
      nominee.dispose();
    }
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

  int get _totalPercentage => _nominees.fold(
        0,
        (total, nominee) =>
            total + (int.tryParse(nominee.percentageController.text) ?? 0),
      );

  bool get _isLocked =>
      _controller.nomineeOtpRequested.value ||
      _controller.nomineeRequestSubmitted.value;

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

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  String? _validatePercentage(String? value) {
    final text = value?.trim() ?? '';
    final percentage = int.tryParse(text);
    if (percentage == null || percentage < 1 || percentage > 100) {
      return 'Enter a whole percentage from 1 to 100';
    }
    final otherPercentages = _totalPercentage - (int.tryParse(text) ?? 0);
    if (otherPercentages + percentage > 100) {
      return 'Nominee total cannot exceed 100%';
    }
    return null;
  }

  void _addNominee() {
    if (_isLocked || _totalPercentage >= 100) return;
    setState(() => _nominees.add(_NomineeEntry()));
  }

  void _removeNominee(int index) {
    if (_isLocked || _nominees.length <= 1) return;
    late final _NomineeEntry removed;
    setState(() {
      removed = _nominees.removeAt(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  Future<void> _selectDocument(
    _NomineeEntry nominee,
    _NomineeDocument document,
  ) async {
    if (_isLocked) return;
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
    if (source == null || !mounted) return;

    final image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1600,
    );
    if (image == null || !mounted) return;

    final extension = image.path.split('.').last.toLowerCase();
    if (extension != 'jpg' && extension != 'jpeg') {
      _controller.nomineeErrorMessage.value =
          '${document.label}: choose a JPG or JPEG image.';
      return;
    }

    final file = File(image.path);
    if (await file.length() > 300 * 1024) {
      _controller.nomineeErrorMessage.value =
          '${document.label}: image must be 300 KB or smaller.';
      return;
    }
    if (!mounted) return;

    setState(() => nominee.documents[document] = file);
    _controller.nomineeErrorMessage.value = '';
  }

  List<NomineeUpdateData>? _collectNominees() {
    if (!(_formKey.currentState?.validate() ?? false)) return null;
    if (_totalPercentage > 100) {
      _controller.nomineeErrorMessage.value =
          'The total nominee percentage cannot exceed 100%.';
      return null;
    }
    for (var index = 0; index < _nominees.length; index++) {
      final nominee = _nominees[index];
      for (final document in _NomineeDocument.values) {
        if (nominee.documents[document] == null) {
          _controller.nomineeErrorMessage.value =
              'Please upload ${document.label.toLowerCase()} for nominee ${index + 1}.';
          return null;
        }
      }
    }

    return _nominees
        .map(
          (nominee) => NomineeUpdateData(
            name: nominee.nameController.text.trim(),
            mobile: nominee.mobileController.text.trim(),
            relationship: nominee.relationshipController.text.trim(),
            percentage: int.parse(nominee.percentageController.text.trim()),
            imagePath: nominee.documents[_NomineeDocument.image]!.path,
            nidFrontPath: nominee.documents[_NomineeDocument.nidFront]!.path,
            nidBackPath: nominee.documents[_NomineeDocument.nidBack]!.path,
            signaturePath: nominee.documents[_NomineeDocument.signature]!.path,
          ),
        )
        .toList();
  }

  Future<void> _requestOTP() async {
    if (_clientCode.isEmpty) {
      _controller.nomineeErrorMessage.value =
          'Select a trading account before requesting an OTP.';
      return;
    }
    final nominees = _collectNominees();
    if (nominees == null) return;

    final requestedClientCode = _clientCode;
    final sent = await _controller.requestNomineeOTP(
      clientCode: requestedClientCode,
      nominees: nominees,
    );
    if (sent) _otpClientCode = requestedClientCode;
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      _controller.nomineeErrorMessage.value = 'Enter the verification code.';
      return;
    }
    final clientCode = _otpClientCode ?? _clientCode;
    if (clientCode.isEmpty) {
      _controller.nomineeErrorMessage.value =
          'Select a trading account before verifying the OTP.';
      return;
    }
    await _controller.verifyNomineeOTP(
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

  Widget _documentPicker(
    BuildContext context,
    _NomineeEntry nominee,
    _NomineeDocument document,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final file = nominee.documents[document];
    return InkWell(
      onTap: _isLocked ? null : () => _selectDocument(nominee, document),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: file == null
                ? (isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
                : primary.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            if (file == null)
              Icon(document.icon, color: primary)
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file,
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF172033),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    file == null
                        ? 'Tap to upload · JPG/JPEG · ≤300 KB'
                        : 'Attached · Tap to change',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF64748B),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              file == null ? Icons.upload_outlined : Icons.check_circle,
              color: primary,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  Widget _nomineeCard(
    BuildContext context,
    _NomineeEntry nominee,
    int index,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF172033);
    final canRemove = _nominees.length > 1;
    return Container(
      key: ObjectKey(nominee),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFFAFBFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Nominee ${index + 1}',
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (canRemove && !_isLocked)
                TextButton.icon(
                  onPressed: () => _removeNominee(index),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: nominee.nameController,
            readOnly: _isLocked,
            textCapitalization: TextCapitalization.words,
            style: TextStyle(color: titleColor),
            decoration: _decoration(
              context,
              'Full name',
              Icons.person_outline_rounded,
            ),
            validator: (value) => _required(value, 'Name'),
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: nominee.mobileController,
            readOnly: _isLocked,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: TextStyle(color: titleColor),
            decoration: _decoration(
              context,
              'Mobile number',
              Icons.phone_android_rounded,
            ),
            validator: (value) => _required(value, 'Mobile number'),
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: nominee.relationshipController,
            readOnly: _isLocked,
            textCapitalization: TextCapitalization.words,
            style: TextStyle(color: titleColor),
            decoration: _decoration(
              context,
              'Relationship',
              Icons.diversity_1_outlined,
            ),
            validator: (value) => _required(value, 'Relationship'),
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: nominee.percentageController,
            readOnly: _isLocked,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            style: TextStyle(color: titleColor),
            decoration: _decoration(
              context,
              'Percentage (%)',
              Icons.pie_chart_outline_rounded,
            ),
            onChanged: (_) => setState(() {}),
            validator: _validatePercentage,
          ),
          const SizedBox(height: 12),
          ..._NomineeDocument.values.map(
            (document) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _documentPicker(context, nominee, document),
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

    return Obx(() {
      final isSubmitted = _controller.nomineeRequestSubmitted.value;
      final isOtpRequested = _controller.nomineeOtpRequested.value;
      final isLoading = _controller.nomineeIsLoading.value;
      final canSubmitUpdate = _controller.canSubmitUpdateRequest(
        clientCode: _clientCode,
        section: 'Nominee',
      );
      final canAddNominee =
          !isOtpRequested && !isSubmitted && _totalPercentage < 100;
      return Container(
        padding: const EdgeInsets.all(16),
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
                      Icon(Icons.people_alt_outlined, color: primary, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nominee Update',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Add nominees and assign their share of the total percentage',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : Colors.blueGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total Percentage',
                      style: TextStyle(
                        color: titleColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: _totalPercentage >= 100
                          ? const Color(0xFF16A34A)
                          : primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_totalPercentage%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Maximum 100%',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF64748B),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.account_circle_outlined, size: 18, color: primary),
                  const SizedBox(width: 8),
                  Text(
                    'Client Code: ${_otpClientCode ?? (_clientCode.isEmpty ? 'Not selected' : _clientCode)}',
                    style: TextStyle(
                      color: titleColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (isSubmitted) ...[
              const SizedBox(height: 16),
              _messageCard(
                _controller.nomineeStatusMessage.value,
                isError: false,
              ),
            ] else ...[
              const SizedBox(height: 14),
              Form(
                key: _formKey,
                child: Column(
                  children: List.generate(
                    _nominees.length,
                    (index) => _nomineeCard(
                      context,
                      _nominees[index],
                      index,
                    ),
                  ),
                ),
              ),
              if (canAddNominee)
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _addNominee,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Add Nominee'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primary,
                      side: BorderSide(color: primary.withValues(alpha: 0.6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                )
              else if (_totalPercentage >= 100)
                _messageCard(
                  'The nominee allocation has reached 100%. No more nominees can be added.',
                  isError: false,
                ),
              if (isOtpRequested) ...[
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
                    style: TextStyle(
                      color: isDark ? const Color(0xFFCBD5E1) : Colors.blueGrey,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
              if (_controller.nomineeErrorMessage.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                _messageCard(
                  _controller.nomineeErrorMessage.value,
                  isError: true,
                ),
              ],
              if (_controller.nomineeStatusMessage.value.isNotEmpty) ...[
                const SizedBox(height: 10),
                _messageCard(
                  _controller.nomineeStatusMessage.value,
                  isError: false,
                ),
              ],
              UpdateRequestAvailability(
                controller: _controller,
                clientCode: _clientCode,
                section: 'Nominee',
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isLoading || !canSubmitUpdate
                      ? null
                      : (isOtpRequested ? _verifyOTP : _requestOTP),
                  icon: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(isOtpRequested
                          ? Icons.verified_rounded
                          : Icons.mark_email_read_outlined),
                  label: Text(
                    isLoading
                        ? 'Please wait...'
                        : (isOtpRequested
                            ? 'Verify OTP & Submit'
                            : 'Request OTP'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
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

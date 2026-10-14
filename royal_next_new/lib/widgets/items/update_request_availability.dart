import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/controller/information_update_controller.dart';

class UpdateRequestAvailability extends StatelessWidget {
  const UpdateRequestAvailability({
    super.key,
    required this.controller,
    required this.clientCode,
    required this.section,
  });

  final InformationUpdateController controller;
  final String clientCode;
  final String section;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final check = controller.updateRequestChecks[section];
      final isChecking =
          check == null || check.clientCode != clientCode || check.isLoading;
      final isError = !isChecking && !check.isSuccessful;
      final color = isChecking
          ? Theme.of(context).colorScheme.primary
          : isError
              ? const Color(0xFFDC2626)
              : check.exists
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF15803D);
      final message = isChecking
          ? 'Checking for an existing $section update request...'
          : check.message;

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isChecking)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color,
                ),
              )
            else
              Icon(
                isError || check.exists
                    ? Icons.error_outline
                    : Icons.info_outline,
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
            if (isError)
              TextButton(
                onPressed: () => controller.checkUpdateRequest(
                  clientCode: clientCode,
                  section: section,
                ),
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    });
  }
}

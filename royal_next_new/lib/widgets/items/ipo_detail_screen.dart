import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/controller/IpoController.dart';
import 'package:royal_next_app/model/ipo_detail_model.dart';

class IpoDetailsScreen extends StatefulWidget {
  final String name;

  const IpoDetailsScreen({super.key, required this.name});

  @override
  State<IpoDetailsScreen> createState() => _IpoDetailsScreenState();
}

class _IpoDetailsScreenState extends State<IpoDetailsScreen> {
  final IpoController _controller = Get.find();
  final _formKey = GlobalKey<FormState>();
  late String amount;

  @override
  void initState() {
    super.initState();
    _controller.fetchIpoDetail(widget.name);
    _controller.fetchLedgerBal();
  }

  @override
  void dispose() {
    _controller.updatePrice(0);
    _controller.updateLot(1);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLight =
        Theme.of(context).colorScheme.brightness == Brightness.light;
    final background = isLight
        ? const Color(0xFFF3F7F7)
        : const Color(0xFF101A1A);
    final surface =
        isLight ? Colors.white : const Color(0xFF1C2B2B);
    final foreground =
        isLight ? const Color(0xFF203030) : Colors.white;
    const primary = Colors.teal;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        title: const Text('Apply IPO'),
      ),
      backgroundColor: background,
      body: Obx(() {
        if (_controller.isIpoDetailLoading.value ||
            _controller.ledgerLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: primary.shade700),
          );
        }
        if (_controller.ipoDetails.isEmpty) {
          return Center(
            child: Text(
              'IPO details are not available right now.',
              style: TextStyle(color: foreground, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          );
        }

        final detail = _controller.ipoDetails.first;
        final ledgerBal = _controller.ledgerBal.value.ledgerBalance;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _detailsCard(detail, surface, foreground, isLight),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isLight
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppConstants.sharedPreference.read("selectedUserName")} '
                      '(${AppConstants.sharedPreference.read("aCode")})',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ledger Balance: ${ledgerBal.toString()}',
                      style: TextStyle(
                        color: foreground.withValues(alpha: 0.75),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: DropdownButtonFormField<int>(
                        dropdownColor: surface,
                        style: TextStyle(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                        iconEnabledColor: primary.shade700,
                        validator: (value) {
                          if (value == null) {
                            return 'Select total amount';
                          }
                          return value > ledgerBal.toInt()
                              ? 'Insufficient Balance'
                              : null;
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: surface,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                BorderSide(color: primary.withValues(alpha: 0.4)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: primary.shade700,
                              width: 1.5,
                            ),
                          ),
                          hintText: 'Select Total Amount',
                          hintStyle: TextStyle(
                            color: foreground.withValues(alpha: 0.55),
                          ),
                          prefixText: '৳ ',
                          prefixStyle: TextStyle(
                            color: foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        items: [10000]
                            .map(
                              (value) => DropdownMenuItem<int>(
                                value: value,
                                child: Text(
                                  value.toString(),
                                  style: TextStyle(color: foreground),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          _controller.updatePrice(value);
                          _controller.updateLot(int.parse(detail.price));
                          _formKey.currentState?.validate();
                          amount = value.toString();
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _controller.applyOnlineIpo(
                              detail.ipoName,
                              ledgerBal.toString(),
                              amount,
                              false,
                            );
                          }
                        },
                        icon: const Icon(Icons.send_rounded),
                        label: const Text(
                          'APPLY IPO',
                          style: TextStyle(
                            letterSpacing: 1,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _detailsCard(
    IpoDetailModel detail,
    Color surface,
    Color foreground,
    bool isLight,
  ) {
    final rows = <(String, String)>[
      ('Company Name', detail.ipocName),
      ('IPO Name', detail.ipoName),
      (
        'Lot Size',
        _controller.finaLot.value > 0
            ? _controller.finaLot.toString()
            : detail.lotSize,
      ),
      ('Price', detail.price),
      ('Start Date', detail.startDate),
      ('End Date', detail.endDate),
      (
        'Total Price',
        _controller.finalPrice.value > 0
            ? _controller.finalPrice.toString()
            : detail.tPrice,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isLight
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assessment_outlined,
                  color: Colors.teal.shade700, size: 22),
              const SizedBox(width: 8),
              Text(
                'IPO DETAILS',
                style: TextStyle(
                  color: foreground,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 4),
          for (final row in rows)
            _detailRow(row.$1, row.$2, foreground),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, Color foreground) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                color: foreground.withValues(alpha: 0.65),
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: foreground,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

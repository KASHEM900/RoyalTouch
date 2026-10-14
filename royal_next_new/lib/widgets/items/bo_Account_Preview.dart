import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/shared/bo_paymenr_page.dart';
import 'package:royal_next_app/utils/util.dart';
import 'package:uuid/uuid.dart';
import '../../network/remote_service.dart';

class BOAccountPreviewPage extends StatefulWidget {
  final String trackingNo;
  const BOAccountPreviewPage({Key? key, required this.trackingNo})
      : super(key: key);

  @override
  State<BOAccountPreviewPage> createState() => _BOAccountPreviewPageState();
}

class _BOAccountPreviewPageState extends State<BOAccountPreviewPage> {
  Map<String, dynamic>? previewData;
  bool isLoading = true;
  String error = '';
  bool agreed = false;
  final GlobalKey<FormState> _formKeyDeposit = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    fetchPreview();
  }

  Future<void> fetchPreview() async {
    setState(() {
      isLoading = true;
      error = '';
    });
    try {
      final result =
          await RemoteService.boPreviewAccountHolder(widget.trackingNo);
      print(result);
      if (result != null && result['success'] == true) {
        setState(() {
          previewData = result;
          isLoading = false;
        });
      } else {
        setState(() {
          error = result?['message'] ?? 'Failed to load data.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Widget _buildImage(String? base64) {
    if (base64 == null || base64.isEmpty) {
      return Container(color: Colors.blue, width: 120, height: 120);
    }
    try {
      Uint8List bytes = base64Decode(base64);
      return Image.memory(bytes, width: 120, height: 120, fit: BoxFit.cover);
    } catch (_) {
      return Container(color: Colors.blue, width: 120, height: 120);
    }
  }

  Widget _buildField(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: TextFormField(
        initialValue: value,
        enabled: false,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color.fromARGB(255, 195, 193, 193),
          border: OutlineInputBorder(),
        ),
        style:
            const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Preview',
            style: TextStyle(
                color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF1565C0)),
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error.isNotEmpty
              ? Center(
                  child: Text(error, style: const TextStyle(color: Colors.red)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Account Holder Info
                      const SizedBox(height: 8),
                      _buildField(
                          'First Name',
                          previewData?['accoundHolderInfo']?['fFirstName'] ??
                              ''),
                      _buildField(
                          'Last Name',
                          previewData?['accoundHolderInfo']?['fLastName'] ??
                              ''),
                      _buildField('Date Of Birth (DD/MM/YYYY)',
                          previewData?['accoundHolderInfo']?['fDoB'] ?? ''),
                      _buildField('Gender',
                          previewData?['accoundHolderInfo']?['fSex'] ?? ''),
                      _buildField('Father’s Name',
                          previewData?['accoundHolderInfo']?['fFName'] ?? ''),
                      _buildField('Mother’s Name',
                          previewData?['accoundHolderInfo']?['fMName'] ?? ''),
                      _buildField(
                          'Spouse Name',
                          previewData?['accoundHolderInfo']?['fSpouseName'] ??
                              ''),
                      _buildField(
                          'Occupation',
                          previewData?['accoundHolderInfo']?['fOccupation'] ??
                              ''),
                      _buildField('NID',
                          previewData?['accoundHolderInfo']?['fNID'] ?? ''),

                      const SizedBox(height: 8),
                      // Second Account Holder section (conditionally shown)
                      (() {
                        final jFastName =
                            previewData?['secondAccoundHolderInfo']
                                    ?['jFastName'] ??
                                '';
                        final jLastName =
                            previewData?['secondAccoundHolderInfo']
                                    ?['jLastName'] ??
                                '';
                        if ((jFastName == null ||
                                jFastName.toString().trim().isEmpty) &&
                            (jLastName == null ||
                                jLastName.toString().trim().isEmpty)) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              color: Colors.red[700],
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: const Center(
                                  child: Text('Second Account Holder',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold))),
                            ),
                            const SizedBox(height: 8),
                            _buildField('First Name', jFastName),
                            _buildField('Last Name', jLastName),
                            _buildField(
                                'Date Of Birth (DD/MM/YYYY)',
                                previewData?['secondAccoundHolderInfo']
                                        ?['jDoB'] ??
                                    ''),
                            _buildField(
                                'NID',
                                previewData?['secondAccoundHolderInfo']
                                        ?['jNID'] ??
                                    ''),
                            _buildField(
                                'Gender',
                                previewData?['secondAccoundHolderInfo']
                                        ?['jSex'] ??
                                    ''),
                          ],
                        );
                      })(),

                      const SizedBox(height: 8),
                      Container(
                        color: Colors.red[700],
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: const Center(
                            child: Text('A/C Holder Address',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold))),
                      ),
                      _buildField(
                          'Current Address',
                          previewData?['accoundHolderAddressInfo']
                                  ?['fAddress'] ??
                              ''),
                      _buildField(
                          'City',
                          previewData?['accoundHolderAddressInfo']?['fCity'] ??
                              ''),
                      _buildField(
                          'Post Code',
                          previewData?['accoundHolderAddressInfo']
                                  ?['fPostCode'] ??
                              ''),
                      _buildField(
                          'State/Division',
                          previewData?['accoundHolderAddressInfo']
                                  ?['fDivision'] ??
                              ''),
                      _buildField(
                          'Country',
                          previewData?['accoundHolderAddressInfo']
                                  ?['fCountry'] ??
                              ''),
                      const SizedBox(height: 8),
                      Container(
                        color: Colors.red[700],
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: const Center(
                            child: Text('Bank Information',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold))),
                      ),
                      _buildField(
                          'Name of Bank',
                          previewData?['accountHolderBankInfo']?['bankname'] ??
                              ''),
                      _buildField(
                          'District',
                          previewData?['accountHolderBankInfo']
                                  ?['bankdistrict'] ??
                              ''),
                      _buildField(
                          'Branch',
                          previewData?['accountHolderBankInfo']
                                  ?['bankbranch'] ??
                              ''),
                      _buildField(
                          'Routing Number',
                          previewData?['accountHolderBankInfo']?['routing'] ??
                              ''),
                      _buildField('Account Number',
                          previewData?['accountHolderBankInfo']?['ac'] ?? ''),
                      _buildField('TIN (If Any)',
                          previewData?['accountHolderBankInfo']?['tin'] ?? ''),
                      const SizedBox(height: 8),
                      Container(
                        color: Colors.red[700],
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: const Center(
                            child: Text('Uploaded Documents',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold))),
                      ),
                      const SizedBox(height: 8),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        children: [
                          _buildImage(
                              previewData?['accountsImages']?['fImage']),
                          _buildImage(
                              previewData?['accountsImages']?['fNIDFont']),
                          _buildImage(
                              previewData?['accountsImages']?['fNIDBack']),
                          _buildImage(previewData?['accountsImages']?['fSig']),
                          // Show second account holder images only if info exists
                          if ((previewData?['secondAccoundHolderInfo']
                                          ?['jFastName']
                                      ?.toString()
                                      .trim()
                                      .isNotEmpty ??
                                  false) ||
                              (previewData?['secondAccoundHolderInfo']
                                          ?['jLastName']
                                      ?.toString()
                                      .trim()
                                      .isNotEmpty ??
                                  false)) ...[
                            _buildImage(
                                previewData?['accountsImages']?['jImage']),
                            _buildImage(
                                previewData?['accountsImages']?['jNIDFont']),
                            _buildImage(
                                previewData?['accountsImages']?['jNIDBack']),
                            _buildImage(
                                previewData?['accountsImages']?['jSig']),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: agreed,
                            onChanged: (val) {
                              setState(() {
                                agreed = val ?? false;
                              });
                            },
                          ),
                          const Expanded(
                            child: Text(
                              'I, hereby agree to all the terms and conditions. To learn more about the rules, regulations and terms, click here',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: agreed
                            ? () async {
                                if (previewData?['boPayment'] == 'paid') {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("You are already paid."),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }
                                setState(() => isLoading = true);
                                var ip = await MyUtil().getPublicIP();
                                String mobile = previewData?['mobile'] ?? '';

                                await BOPaymentPage(
                                  amount: previewData?['amount'],
                                  //amount: '10',
                                  ip: ip!,
                                  transactionId: const Uuid().v1(),
                                  trackingNo: widget.trackingNo,
                                  mobileNo: mobile,
                                ).initPayment(context);
                                setState(() => isLoading = false);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: agreed
                              ? const Color(0xFF1976D2)
                              : Colors.grey[400],
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Proceed To Pay',
                            style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 120,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[400],
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Back',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

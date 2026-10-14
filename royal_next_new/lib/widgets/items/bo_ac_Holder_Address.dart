import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_acHolder_address_model.dart';
import 'package:royal_next_app/controller/bo_acHolder_address_controller.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/common/royal_touch_drawer.dart';

class BOAcHolderAddressPage extends StatefulWidget {
  final String trackingNo;
  const BOAcHolderAddressPage({Key? key, required this.trackingNo})
      : super(key: key);

  @override
  State<BOAcHolderAddressPage> createState() => _BOAcHolderAddressPageState();
}

class _BOAcHolderAddressPageState extends State<BOAcHolderAddressPage> {
  Map<String, dynamic>? previewData;
  bool isLoading = true;
  String error = '';
  bool agreed = false;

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
      print(result?['accoundHolderAddressInfo']);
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

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _postCodeController = TextEditingController();
  final TextEditingController _divisionController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final BOAcHolderAddressController _controller =
      Get.put(BOAcHolderAddressController());

  @override
  Widget build(BuildContext context) {
    final accoundHolderAddressInfo = previewData?['accoundHolderAddressInfo'];
    // Set controller values if previewData is available and controller is empty
    if (accoundHolderAddressInfo != null) {
      if (_addressController.text.isEmpty &&
          accoundHolderAddressInfo['fAddress'] != null) {
        _addressController.text = accoundHolderAddressInfo['fAddress'] ?? '';
      }
      if (_cityController.text.isEmpty &&
          accoundHolderAddressInfo['fCity'] != null) {
        _cityController.text = accoundHolderAddressInfo['fCity'] ?? '';
      }
      if (_postCodeController.text.isEmpty &&
          accoundHolderAddressInfo['fPostCode'] != null) {
        _postCodeController.text = accoundHolderAddressInfo['fPostCode'] ?? '';
      }
      if (_divisionController.text.isEmpty &&
          accoundHolderAddressInfo['fDivision'] != null) {
        _divisionController.text = accoundHolderAddressInfo['fDivision'] ?? '';
      }
      if (_countryController.text.isEmpty &&
          accoundHolderAddressInfo['fCountry'] != null) {
        _countryController.text = accoundHolderAddressInfo['fCountry'] ?? '';
      }
    }

    final trackingNo = widget.trackingNo;
    return Scaffold(
      drawer: RoyalTouchDrawer(trackingNo: trackingNo),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        title: const Text(
          'Account Holder Address',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 32),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: 'BO PROFILE MENU',
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildAddressField(_addressController, 'Current Address'),
                  const SizedBox(height: 8),
                  _buildField(_cityController, 'City'),
                  const SizedBox(height: 8),
                  _buildField(_postCodeController, 'Post Code'),
                  const SizedBox(height: 8),
                  _buildField(_divisionController, 'State/Division'),
                  const SizedBox(height: 8),
                  _buildField(_countryController, 'Country'),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Back',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20)),
                      ),
                      Obx(() => ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1565C0),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 12),
                            ),
                            onPressed: _controller.isLoading.value
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      final address = BOAccHolderAddress(
                                        TRACKINGNO: widget.trackingNo,
                                        fAddress: _addressController.text,
                                        fCity: _cityController.text,
                                        fPostCode: _postCodeController.text,
                                        fDivision: _divisionController.text,
                                        fCountry: _countryController.text,
                                      );
                                      await _controller
                                          .submitAndNavigate(address);
                                    }
                                  },
                            child: _controller.isLoading.value
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text('Next',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20)),
                          )),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressField(TextEditingController controller, String hint) {
    return TextFormField(
      controller: controller,
      maxLines: 2,
      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey,
        labelText: hint,
        labelStyle:
            const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        border: InputBorder.none,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      textAlign: TextAlign.left,
      inputFormatters: [
        // 👇 এই formatter user যা টাইপ করবে সেটাকে uppercase করবে
        TextInputFormatter.withFunction(
          (oldValue, newValue) => TextEditingValue(
            text: newValue.text.toUpperCase(),
            selection: newValue.selection,
          ),
        ),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$hint is required';
        }
        return null;
      },
    );
  }

  Widget _buildField(TextEditingController controller, String hint) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey,
        labelText: hint,
        labelStyle:
            const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        border: InputBorder.none,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      textAlign: TextAlign.left,
      inputFormatters: [
        // 👇 এই formatter user যা টাইপ করবে সেটাকে uppercase করবে
        TextInputFormatter.withFunction(
          (oldValue, newValue) => TextEditingValue(
            text: newValue.text.toUpperCase(),
            selection: newValue.selection,
          ),
        ),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$hint is required';
        }
        return null;
      },
    );
  }
}

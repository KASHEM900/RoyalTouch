import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_Second_AcHolder_model.dart';
import 'package:royal_next_app/controller/bo_Second_AcHolder_Controller.dart';
import 'package:flutter/services.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/bo_ac_Holder_Address.dart';
import 'package:royal_next_app/widgets/common/royal_touch_drawer.dart';

class BOSecondAcHolderPage extends StatefulWidget {
  final String trackingNo;
  final String firstName;
  final String lastName;

  const BOSecondAcHolderPage({
    Key? key,
    required this.trackingNo,
    required this.firstName,
    required this.lastName,
  }) : super(key: key);

  @override
  State<BOSecondAcHolderPage> createState() => _BOSecondAcHolderPageState();
}

class _BOSecondAcHolderPageState extends State<BOSecondAcHolderPage> {
  Widget _buildFieldController(TextEditingController controller, String hint,
      {bool enabled = true}) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color.fromARGB(255, 189, 186, 186),
        labelText: hint,
        labelStyle:
            const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        border: InputBorder.none,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      textAlign: TextAlign.left,
      keyboardType: hint == 'NID' ? TextInputType.number : TextInputType.text,
      inputFormatters: [
        if (hint == 'NID')
          FilteringTextInputFormatter.digitsOnly
        else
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
        if (hint == 'NID') {
          final len = value.trim().length;
          if (!(len == 10 || len == 13 || len == 17)) {
            return 'NID must be 10, 13, or 17 digits';
          }
        }
        return null;
      },
    );
  }

  Widget _buildDateField(TextEditingController controller, String hint) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color.fromARGB(255, 189, 186, 186),
        labelText: hint,
        labelStyle:
            const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        border: InputBorder.none,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_today, color: Colors.black),
          onPressed: () async {
            DateTime? picked = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: Color.fromARGB(255, 64, 21, 192),
                      onPrimary: Color.fromARGB(255, 105, 139, 234),
                      surface: Color.fromARGB(255, 234, 226, 226),
                      onSurface: Colors.black,
                    ),
                    dialogBackgroundColor: Colors.white,
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              controller.text =
                  "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year.toString().padLeft(4, '0')}";
            }
          },
        ),
      ),
      textAlign: TextAlign.left,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Date of Birth is required';
        }
        return null;
      },
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      value: _gender,
      dropdownColor: Colors.white,
      items: ['Male', 'Female']
          .map((g) => DropdownMenuItem(
              value: g,
              child:
                  Text(g, style: const TextStyle(fontWeight: FontWeight.bold))))
          .toList(),
      onChanged: (val) {
        setState(() {
          _gender = val ?? 'Male';
        });
      },
      decoration: const InputDecoration(
        filled: true,
        fillColor: Color.fromARGB(255, 189, 186, 186),
        labelText: 'Gender',
        labelStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Gender is required';
        }
        return null;
      },
    );
  }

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
      //print(result?['secondAccoundHolderInfo']);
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
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _nidController = TextEditingController();
  String _gender = 'Male';
  // String? _previewGender; // Removed unused field
  final BOSecondAcHolderController _controller =
      Get.put(BOSecondAcHolderController());

  @override
  Widget build(BuildContext context) {
    final secondAccoundHolderInfo = previewData?['secondAccoundHolderInfo'];
    //print("acc: ${secondAccoundHolderInfo ?? 'No data'}");

    // Set controller values if previewData is available and controller is empty
    if (secondAccoundHolderInfo != null) {
      // Only set controllers if they are empty (first load)
      if (_firstNameController.text.isEmpty) {
        _firstNameController.text =
            secondAccoundHolderInfo['jFastName'] ?? widget.firstName;
      }
      if (_lastNameController.text.isEmpty) {
        _lastNameController.text =
            secondAccoundHolderInfo['jLastName'] ?? widget.lastName;
      }
      if (_dobController.text.isEmpty) {
        _dobController.text = secondAccoundHolderInfo['jDoB'] ?? '';
      }
      if (_nidController.text.isEmpty) {
        _nidController.text = secondAccoundHolderInfo['jNID'] ?? '';
      }
      // Ensure gender is always valid for dropdown
      String genderValue =
          (secondAccoundHolderInfo['jSex'] ?? '').toString().toUpperCase();
      if (genderValue != 'Male' && genderValue != 'Female') {
        genderValue = 'Male';
      }
      _gender = genderValue;
    }
    final trackingNo = widget.trackingNo;
    return Scaffold(
      drawer: RoyalTouchDrawer(trackingNo: trackingNo),
      appBar: AppBar(
        backgroundColor: const Color(0xFF337AB7),
        elevation: 0,
        title: const Text('Second Account Holder Information',
            style: TextStyle(
                color: Color.fromARGB(255, 245, 246, 247),
                fontWeight: FontWeight.bold,
                fontSize: 22)),
        centerTitle: true,
        iconTheme:
            const IconThemeData(color: Color.fromARGB(255, 245, 246, 247)),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu,
                color: Color.fromARGB(255, 245, 246, 247), size: 32),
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
                  _buildFieldController(
                    _firstNameController,
                    'First Name',
                  ),
                  const SizedBox(height: 8),
                  _buildFieldController(
                    _lastNameController,
                    'Last Name',
                  ),
                  const SizedBox(height: 8),
                  _buildDateField(_dobController, 'Date Of Birth'),
                  const SizedBox(height: 8),
                  _buildGenderDropdown(),
                  const SizedBox(height: 8),
                  _buildFieldController(_nidController, 'NID'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF337AB7),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Back',
                            style: TextStyle(
                                color: Color.fromARGB(255, 245, 246, 247),
                                fontWeight: FontWeight.bold,
                                fontSize: 20)),
                      ),
                      Obx(() => ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF337AB7),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 12),
                            ),
                            onPressed: _controller.isLoading.value
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      final holder = BOSecondAccHolder(
                                        TRACKINGNO: widget.trackingNo,
                                        jFastName: _firstNameController.text,
                                        jLastName: _lastNameController.text,
                                        jDoB: _dobController.text,
                                        jSex: _gender,
                                        jNID: _nidController.text,
                                      );
                                      await _controller.submit(holder);
                                      if (_controller.success.value) {
                                        await fetchPreview(); // Re-fetch preview data after successful submit
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            backgroundColor: Colors.white,
                                            title: const Text('Success',
                                                style: TextStyle(
                                                    color: Colors.green)),
                                            content: const Text(
                                                'Second Account Holder Information Updated !!'),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          BOAcHolderAddressPage(
                                                              trackingNo: widget
                                                                  .trackingNo),
                                                    ),
                                                  );
                                                },
                                                child: const Text('OK',
                                                    style: TextStyle(
                                                        color: Colors.black)),
                                              ),
                                            ],
                                          ),
                                        );
                                      } else if (_controller
                                          .errorMessage.value.isNotEmpty) {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            backgroundColor: Colors.white,
                                            title: const Text('Error',
                                                style: TextStyle(
                                                    color: Colors.red)),
                                            content: Text(
                                                _controller.errorMessage.value),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.of(context).pop(),
                                                child: const Text('OK'),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                    }
                                  },
                            child: _controller.isLoading.value
                                ? const CircularProgressIndicator(
                                    color: Color.fromARGB(255, 245, 246, 247))
                                : const Text('Next',
                                    style: TextStyle(
                                        color:
                                            Color.fromARGB(255, 245, 246, 247),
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
}

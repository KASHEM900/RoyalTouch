import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_acHolder_model.dart';
import 'package:royal_next_app/controller/bo_acc_holder_controller.dart';
import 'package:flutter/services.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/bo_Second_AcHolder.dart';
import 'package:royal_next_app/widgets/common/royal_touch_drawer.dart';

class BOJointFirstAccHolderPage extends StatefulWidget {
  final String trackingNo;
  final String firstName;
  final String lastName;

  const BOJointFirstAccHolderPage({
    Key? key,
    required this.trackingNo,
    required this.firstName,
    required this.lastName,
  }) : super(key: key);

  @override
  State<BOJointFirstAccHolderPage> createState() =>
      _BOJointFirstAccHolderPageState();
}

class _BOJointFirstAccHolderPageState extends State<BOJointFirstAccHolderPage> {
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
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _fatherController = TextEditingController();
  final TextEditingController _motherController = TextEditingController();
  final TextEditingController _spouseController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _nidController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  String _gender = 'Male';
  String? _previewGender;
  final BOAccHolderController _controller = Get.put(BOAccHolderController());

  @override
  Widget build(BuildContext context) {
    final accountHolderInfo = previewData?['accoundHolderInfo'];
    if (accountHolderInfo != null) {
      if (_firstNameController.text.isEmpty &&
          accountHolderInfo['fFirstName'] != null) {
        _firstNameController.text =
            accountHolderInfo['fFirstName'] ?? widget.firstName;
      }
      if (_lastNameController.text.isEmpty &&
          accountHolderInfo['fLastName'] != null) {
        _lastNameController.text =
            accountHolderInfo['fLastName'] ?? widget.lastName;
      }
      if (_dobController.text.isEmpty && accountHolderInfo['fDoB'] != null) {
        _dobController.text = accountHolderInfo['fDoB'] ?? '';
      }
      if (_fatherController.text.isEmpty &&
          accountHolderInfo['fFName'] != null) {
        _fatherController.text = accountHolderInfo['fFName'] ?? '';
      }
      if (_motherController.text.isEmpty &&
          accountHolderInfo['fMName'] != null) {
        _motherController.text = accountHolderInfo['fMName'] ?? '';
      }
      if (_spouseController.text.isEmpty &&
          accountHolderInfo['fSpouseName'] != null) {
        _spouseController.text = accountHolderInfo['fSpouseName'] ?? '';
      }
      if (_occupationController.text.isEmpty &&
          accountHolderInfo['fOccupation'] != null) {
        _occupationController.text = accountHolderInfo['fOccupation'] ?? '';
      }
      if (_nidController.text.isEmpty && accountHolderInfo['fNID'] != null) {
        _nidController.text = accountHolderInfo['fNID'] ?? '';
      }
      if (_previewGender == null &&
          accountHolderInfo['fSex'] != null &&
          accountHolderInfo['fSex'].toString().isNotEmpty) {
        _previewGender = accountHolderInfo['fSex'];
        _gender = _previewGender!;
      }
    }

    final trackingNo = widget.trackingNo;

    return Scaffold(
      drawer: RoyalTouchDrawer(trackingNo: trackingNo),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        title: const Text(
          'First Account Holder Information',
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
                  _buildFieldController(_firstNameController, 'First Name',
                      enabled: false),
                  const SizedBox(height: 8),
                  _buildFieldController(_lastNameController, 'Last Name',
                      enabled: false),
                  const SizedBox(height: 8),
                  _buildDateField(_dobController, 'Date Of Birth'),
                  const SizedBox(height: 8),
                  _buildGenderDropdown(),
                  const SizedBox(height: 8),
                  _buildFieldController(_fatherController, 'Father’s Name'),
                  const SizedBox(height: 8),
                  _buildFieldController(_motherController, 'Mother’s Name'),
                  const SizedBox(height: 8),
                  _buildFieldController(_spouseController, 'Spouse Name'),
                  const SizedBox(height: 8),
                  _buildFieldController(_occupationController, 'Occupation'),
                  const SizedBox(height: 8),
                  _buildFieldController(_nidController, 'NID'),
                  const SizedBox(height: 16),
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
                        child: const Text(
                          'Back',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20),
                        ),
                      ),
                      Obx(
                        () => ElevatedButton(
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
                                    final holder = BOAccHolder(
                                      TRACKINGNO: widget.trackingNo,
                                      fFirstName: accountHolderInfo != null
                                          ? accountHolderInfo['fFirstName'] ??
                                              widget.firstName
                                          : widget.firstName,
                                      fLastName: accountHolderInfo != null
                                          ? accountHolderInfo['fLastName'] ??
                                              widget.lastName
                                          : widget.lastName,
                                      fDoB: _dobController.text,
                                      fSex: _gender,
                                      fFName: _fatherController.text,
                                      fMName: _motherController.text,
                                      fSpouseName: _spouseController.text,
                                      fOccupation: _occupationController.text,
                                      fNID: _nidController.text,
                                    );

                                    await _controller.submit(holder);

                                    if (_controller.success.value) {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          backgroundColor: Colors.white,
                                          title: const Text('Success',
                                              style: TextStyle(
                                                  color: Colors.green)),
                                          content: const Text(
                                              'First Account Holder Information Updated !!'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        BOSecondAcHolderPage(
                                                      trackingNo:
                                                          widget.trackingNo,
                                                      firstName:
                                                          widget.firstName,
                                                      lastName: widget.lastName,
                                                    ),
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
                                              style:
                                                  TextStyle(color: Colors.red)),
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
                                  color: Colors.white)
                              : const Text(
                                  'Next',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20),
                                ),
                        ),
                      ),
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
      keyboardType: hint == 'NID' ? TextInputType.number : TextInputType.text,
      inputFormatters: [
        if (hint == 'NID')
          FilteringTextInputFormatter.digitsOnly
        else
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
          .map(
            (g) => DropdownMenuItem(
              value: g,
              child:
                  Text(g, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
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
}

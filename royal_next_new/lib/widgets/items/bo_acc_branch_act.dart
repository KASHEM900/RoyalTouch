import 'package:flutter/material.dart';
import 'package:royal_next_app/widgets/common/royal_touch_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/model/bo_Acc_branch_AcT_model.dart';
import 'package:royal_next_app/controller/bo_login_controller.dart';
import 'package:royal_next_app/controller/bo_acc_branch_act_controller.dart';
import 'package:royal_next_app/widgets/items/bo_AccHolder.dart';
import 'package:royal_next_app/widgets/items/bo_JointFirst_AccHolder.dart';
import 'package:royal_next_app/network/remote_service.dart';

class BOAccBranchACTPage extends StatefulWidget {
  const BOAccBranchACTPage({Key? key}) : super(key: key);

  @override
  State<BOAccBranchACTPage> createState() => _BOAccBranchACTPageState();
}

class _BOAccBranchACTPageState extends State<BOAccBranchACTPage> {
  final BOLoginController _loginController = Get.find<BOLoginController>();
  final BOAccBranchACTController _branchController =
      Get.put(BOAccBranchACTController());
  String accountType = 'Individual';
  String? selectedBranch;
  final TextEditingController referenceController = TextEditingController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Try to fetch preview data first
      final trackingNo = _loginController.trackingNo.value;
      final preview = await RemoteService.boPreviewAccountHolder(trackingNo);
      final branches = _loginController.branches
          .where((b) => b['value'] != null && b['value'].toString().isNotEmpty)
          .toList();
      print(branches);
      if (preview != null && preview['accoundHolderAcBranchInfo'] != null) {
        final branchInfo = preview['accoundHolderAcBranchInfo'];
        if (branchInfo['toC'] != null &&
            branchInfo['toC'].toString().isNotEmpty) {
          setState(() {
            accountType = branchInfo['toC'];
          });
        }
        if (branchInfo['refarralCode'] != null &&
            branchInfo['refarralCode'].toString().isNotEmpty) {
          setState(() {
            referenceController.text = branchInfo['refarralCode'] == '0'
                ? ''
                : branchInfo['refarralCode'];
          });
        }
        if (branchInfo['desireBranch'] != null && branches.isNotEmpty) {
          final branchName = branchInfo['desireBranch'];
          final found = branches.firstWhere(
            (branch) =>
                branch['text'] == branchName || branch['value'] == branchName,
            orElse: () => null,
          );
          setState(() {
            selectedBranch = found != null ? found['value'] : null;
          });
        } else {
          setState(() {
            selectedBranch = null;
          });
        }
      } else {
        // Fallback to login response if preview data not available
        final toC = _loginController.toC.value;
        final refarralCode = _loginController.refarralCode.value;
        final branchName = _loginController.branchname.value;
        if (toC.isNotEmpty) {
          setState(() {
            accountType = toC;
          });
        }
        if (refarralCode.isNotEmpty) {
          setState(() {
            referenceController.text = refarralCode == '0' ? '' : refarralCode;
          });
        }
        if (branchName.isNotEmpty && branches.isNotEmpty) {
          final found = branches.firstWhere(
            (branch) =>
                branch['text'] == branchName || branch['value'] == branchName,
            orElse: () => null,
          );
          setState(() {
            selectedBranch = found != null ? found['value'] : null;
          });
        } else {
          setState(() {
            selectedBranch = null;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final branches = _loginController.branches;
    final trackingNo = _loginController.trackingNo.value;
    // Ensure selectedBranch is null if not in branches or branches is empty
    final validBranch =
        branches.any((branch) => branch['value'] == selectedBranch);
    final dropdownValue =
        (branches.isEmpty || !validBranch) ? null : selectedBranch;
    return Scaffold(
      drawer: RoyalTouchDrawer(trackingNo: trackingNo),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF337AB7)),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF337AB7), size: 32),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: 'BO PROFILE MENU',
          ),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    const Text(
                      'Select the type of account\nyou want to open',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF337AB7),
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              accountType = 'Individual';
                            });
                          },
                          child: Container(
                            height: 160,
                            width: 220,
                            margin: const EdgeInsets.only(bottom: 24),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: accountType == 'Individual'
                                    ? Color(0xFF337AB7)
                                    : Colors.grey,
                                width: 3,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/bo/Individual.png',
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Individual Account',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              accountType = 'Joint';
                            });
                          },
                          child: Container(
                            height: 160,
                            width: 220,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: accountType == 'Joint'
                                    ? Color(0xFF337AB7)
                                    : Colors.grey,
                                width: 3,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/bo/Joint.png',
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Joint Account',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: DropdownButtonFormField<String>(
                        dropdownColor: const Color.fromARGB(255, 209, 207, 213),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                        value: dropdownValue,
                        hint: const Text(
                          'Select Your Designated RCL Branch',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        items: branches.map<DropdownMenuItem<String>>((branch) {
                          return DropdownMenuItem<String>(
                            value: branch['value'],
                            child: Text(branch['text'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedBranch = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: TextFormField(
                        controller: referenceController,
                        decoration: InputDecoration(
                          hintText: (referenceController.text == '0' &&
                                  referenceController.text.isNotEmpty)
                              ? ''
                              : 'Reference (If Any)',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          hintStyle: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: 180,
                      height: 48,
                      child: Obx(() => ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF337AB7),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _branchController.isLoading.value
                                ? null
                                : () async {
                                    if (selectedBranch != null) {
                                      final trackingNo =
                                          _loginController.trackingNo.value;
                                      final boAccBranchACT = BOAccBranchACT(
                                        TRACKINGNO: trackingNo.toString(),
                                        ToC: accountType,
                                        DesireBranch: selectedBranch!,
                                        RefarralCode: referenceController.text,
                                      );
                                      await _branchController
                                          .submitBranchType(boAccBranchACT);
                                      if (_branchController.success.value) {
                                        final response = _branchController
                                            .responseData.value;
                                        final trackingNo =
                                            response?['trackingNo'] ?? '';
                                        final firstName =
                                            response?['firstName'] ?? '';
                                        final lastName =
                                            response?['lastName'] ?? '';

                                        // Store accountType and trackingNo in SharedPreferences
                                        final prefs = await SharedPreferences
                                            .getInstance();
                                        await prefs.setString(
                                            'accountType', accountType);
                                        await prefs.setString(
                                            'trackingNo', trackingNo);

                                        if (accountType == 'Individual') {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => BOAccHolderPage(
                                                trackingNo: trackingNo,
                                                firstName: firstName,
                                                lastName: lastName,
                                              ),
                                            ),
                                          );
                                        } else if (accountType == 'Joint') {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  BOJointFirstAccHolderPage(
                                                trackingNo: trackingNo,
                                                firstName: firstName,
                                                lastName: lastName,
                                              ),
                                            ),
                                          );
                                        }
                                      } else if (_branchController
                                          .errorMessage.isNotEmpty) {
                                        Get.snackbar(
                                            'Error',
                                            _branchController
                                                .errorMessage.value,
                                            backgroundColor: Colors.red,
                                            colorText: Colors.white);
                                      }
                                    } else {
                                      Get.snackbar(
                                          'Error', 'Please select a branch.',
                                          backgroundColor: Colors.red,
                                          colorText: Colors.white);
                                    }
                                  },
                            child: _branchController.isLoading.value
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text('Next',
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                          )),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:royal_next_app/widgets/items/bo_AccHolder.dart';
import 'package:royal_next_app/widgets/items/bo_JointFirst_AccHolder.dart';
import 'package:royal_next_app/widgets/items/bo_Second_AcHolder.dart';
import 'package:royal_next_app/widgets/items/bo_ac_Holder_Address.dart';
import 'package:royal_next_app/widgets/items/bo_ac_Holder_bank.dart';
import 'package:royal_next_app/widgets/items/bo_acHolder_Photo.dart';
import 'package:royal_next_app/widgets/items/bo_acHolder_NID_Front.dart';
import 'package:royal_next_app/widgets/items/bo_acHolder_NID_Back.dart';
import 'package:royal_next_app/widgets/items/bo_acHolder_Signature.dart';
import 'package:royal_next_app/widgets/items/bo_Second_acHolder_Photo.dart';
import 'package:royal_next_app/widgets/items/bo_Second_acHolder_NID_Front.dart';
import 'package:royal_next_app/widgets/items/bo_Second_acHolder_NID_Back.dart';
import 'package:royal_next_app/widgets/items/bo_Second_acHolder_Signature.dart';
import 'package:royal_next_app/widgets/items/bo_Account_Preview.dart';
import 'package:royal_next_app/widgets/items/bo_acc_branch_act.dart';

class RoyalTouchDrawer extends StatelessWidget {
  final String trackingNo;
  const RoyalTouchDrawer({Key? key, required this.trackingNo})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Color(0xFF337AB7),
            ),
            child: Text('BO PROFILE MENU',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.account_tree_outlined, color: Colors.black),
            title: Text('Account Type & Branch',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => BOAccBranchACTPage()));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.person, color: Colors.black),
            title:
                Text('Account Holder', style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BOAccHolderPage(
                          trackingNo: trackingNo,
                          firstName: '',
                          lastName: '')));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.group, color: Colors.black),
            title: Text('Joint First Account Holder',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BOJointFirstAccHolderPage(
                          trackingNo: trackingNo,
                          firstName: '',
                          lastName: '')));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.person_outline, color: Colors.black),
            title: Text('Second Account Holder',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BOSecondAcHolderPage(
                          trackingNo: trackingNo,
                          firstName: '',
                          lastName: '')));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.home, color: Colors.black),
            title: Text('Account Holder Address',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOAcHolderAddressPage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.account_balance, color: Colors.black),
            title: Text('Account Holder Bank',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOAcHolderBankPage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: const Icon(Icons.photo, color: Colors.black),
            title: const Text('Account Holder Photo',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOAcHolderPhotoPage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.credit_card, color: Colors.black),
            title: Text('Account Holder NID Front',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOAcHolderNIDFrontPage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.credit_card_outlined, color: Colors.black),
            title: Text('Account Holder NID Back',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOAcHolderNIDBackPage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.edit, color: Colors.black),
            title: Text('Account Holder Signature',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOAcHolderSignaturePage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.photo_library, color: Colors.black),
            title: Text('Second Account Holder Photo',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOSecondAcHolderPhotoPage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.credit_card, color: Colors.black),
            title: Text('Second Account Holder NID Front',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BOSecondAcHolderNIDFrontPage(
                          trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.credit_card_outlined, color: Colors.black),
            title: Text('Second Account Holder NID Back',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOSecondAcHolderNIDBackPage(trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.edit, color: Colors.black),
            title: Text('Second Account Holder Signature',
                style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BOSecondAcHolderSignaturePage(
                          trackingNo: trackingNo)));
            },
          ),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.preview, color: Colors.black),
            title:
                Text('Account Preview', style: TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          BOAccountPreviewPage(trackingNo: trackingNo)));
            },
          ),
        ],
      ),
    );
  }
}

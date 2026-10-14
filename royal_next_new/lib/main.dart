import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:royal_next_app/controller/user_selection_controller.dart';
import 'package:royal_next_app/finance_app.dart';
import 'package:royal_next_app/widgets/items/bo_registration.dart';
import 'package:royal_next_app/widgets/login/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  // Initialize the UserSelectionController globally
  Get.put(UserSelectionController());

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .then((value) => runApp(const MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const GetMaterialApp(
      home: FinanceApp(),
      //home: BORegistrationPage(),
    );
  }
}

import 'package:deyni/controllers/Creditor_controller.dart';
import 'package:deyni/controllers/PaidCreditor_controller.dart';
import 'package:deyni/controllers/advance_controller.dart';
import 'package:deyni/controllers/login_controller.dart';
import 'package:deyni/controllers/paid_controller.dart';
import 'package:deyni/local/local_controller.dart';
import 'package:deyni/local/locale.dart';
import 'package:deyni/routes.dart';
import 'package:deyni/views/app_theme.dart';
import 'package:deyni/views/creditors.dart';
import 'package:deyni/views/dashboard_page.dart';
import 'package:deyni/views/login_page.dart';
import 'package:deyni/views/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(AdvanceController());
  Get.put(PaidController());
  Get.put(CreditorController());
  Get.put(PaidCreditorController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminController());
    Get.put(myLocalController());

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'سلفة - Cash Advance',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home:
          //DashboardPage(),
          //Creditors(),
          SplashPage(),
      locale: Get.deviceLocale,
      translations: Mylocal(),
      getPages: routes,
    );
  }
}

import 'package:get/route_manager.dart';

class Mylocal implements Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        "ar": {
          "0": "لوحة التحكم",
          "1": "الصفحة الرئيسية ",
          "2": "عربي",
          "3": " انجليزي",
          "4": "تاريخي",
          "5": "الدفع",
          "6": "تقارير",
          "7": "الإعدادات",
        },
        "en": {
          "0": "Dashboard",
          "1": "home page",
          "2": "arabic",
          "3": "english",
          "4": "historic",
          "5": "Payment",
          "6": "reports",
          "7": "Settings",
        }
      };
}

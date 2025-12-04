import 'package:deyni/controllers/advance_controller.dart';
import 'package:deyni/controllers/paid_controller.dart';
import 'package:get/get.dart';

class AppBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PaidController>(() => PaidController(), fenix: true);
    Get.lazyPut<AdvanceController>(() => AdvanceController(), fenix: true);
  }
}

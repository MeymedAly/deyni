import 'package:get/get.dart';

class DashboardController extends GetxController {
  var selectedIndex = 0.obs;

  void goToPage(int index) {
    selectedIndex.value = index;
  }
}

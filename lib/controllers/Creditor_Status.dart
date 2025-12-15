import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

class CreditorStatus extends GetxController {
  var total = 0.0.obs;
  var paid = 0.0.obs;
  var unpaid = 0.0.obs;
  var startDate = "".obs;
  var endDate = "".obs;
  var nameFilter = "".obs;

  Future<void> loadReports(Database db) async {
    String where = "1=1";
    List args = [];

    if (startDate.value.isNotEmpty && endDate.value.isNotEmpty) {
      where += " AND date BETWEEN ? AND ?";
      args.add(startDate.value);
      args.add(endDate.value);
    }
    if (nameFilter.value.isNotEmpty) {
      where += " AND name LIKE ?";
      args.add("%${nameFilter.value}%");
    }
  }
}

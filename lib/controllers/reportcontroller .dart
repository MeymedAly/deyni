import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

class ReportController extends GetxController {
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

    /*var result = await db.rawQuery("SELECT SUM(amount) as total FROM advances WHERE $where", args);
    total.value = result.first["total"] ?? 0.0;

    var paidRes = await db.rawQuery("SELECT SUM(amount) as total FROM advances WHERE $where AND paid=1", args);
    paid.value = paidRes.first["total"] ?? 0.0;

    var unpaidRes = await db.rawQuery("SELECT SUM(amount) as total FROM advances WHERE $where AND paid=0", args);
    unpaid.value = unpaidRes.first["total"] ?? 0.0;*/
  }
}

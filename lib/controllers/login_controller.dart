import 'package:deyni/models/user_model.dart';
import 'package:get/get.dart';
import '../db/db_helper.dart';

class AdminController extends GetxController {
  final DBHelper db = Get.put(DBHelper());

  Future<AdminModel?> login(String email, String password) async {
    return await db.getAdmin(email, password);
  }
}

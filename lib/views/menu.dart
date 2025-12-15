import 'package:deyni/views/creditors.dart';
import 'package:deyni/views/paidCreditor_home_page.dart';
import 'package:deyni/views/satusCreditor.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:deyni/controllers/Creditor_controller.dart';

class SimpleMenu extends StatelessWidget {
  final CreditorController controller = Get.put(CreditorController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Menu Simple")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // -------- Item 1 --------
            ListTile(
              leading: Icon(Icons.person, size: 32, color: Colors.blue),
              title: Text("قائمة الدا ئنين", style: TextStyle(fontSize: 18)),
              onTap: () {
                Get.to(() => Creditors());
              },
            ),

            // -------- Item 2 --------
            ListTile(
              leading: Icon(Icons.paid, size: 32, color: Colors.green),
              title: Text("قضاء دين", style: TextStyle(fontSize: 18)),
              onTap: () {
                Get.to(() => PaidCreditorHomePage());
              },
            ),

            // -------- Item 2 --------
            ListTile(
              leading:
                  Icon(Icons.bar_chart_rounded, size: 32, color: Colors.orange),
              title: Text("الإحصائيات", style: TextStyle(fontSize: 18)),
              onTap: () {
                Get.to(() => StatsCreditorPage())!
                    .then((_) => controller.refreshCreditorStats());

                //Get.to(() => StatsCreditorPage());
              },
            ),

            //
          ],
        ),
      ),
    );
  }
}

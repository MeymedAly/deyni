import 'package:deyni/controllers/PaidCreditor_controller.dart';
import 'package:deyni/controllers/paid_controller.dart';
import 'package:deyni/models/PaidCreditor%20.dart';
import 'package:deyni/views/edit_creditor.dart';
import 'package:deyni/views/paidCreditor.dart';
import 'package:deyni/views/paid_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ignore: use_key_in_widget_constructors
class PaidCreditorHomePage extends StatelessWidget {
  final PaidCreditorController controller = Get.put(PaidCreditorController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => Get.to(() => const PaidCreditorPage()),
            child: const Text(
              "قضاء دين",
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
        title: const Text('الدين المدفوع'),
      ),
      body: Obx(() {
        final list = controller.paidCredicors;
        if (list.isEmpty) {
          return const Center(
              child:
                  Text('لا توجد دين تم دفعه', style: TextStyle(fontSize: 22)));
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal, // ✅ لو الجدول عريض
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.blue.shade300),
            headingTextStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 16,
            ),
            border: const TableBorder(verticalInside: BorderSide(width: -0)),
            columns: const [
              //DataColumn(label: Text("الحالة", textAlign: TextAlign.center)),
              DataColumn(label: Text("التاريخ")),
              DataColumn(label: Text("المبلغ")),
              DataColumn(label: Text("الرقم")),
              DataColumn(label: Text("الاسم")),
            ],
            rows: list.map((PaidCreditor) {
              return DataRow(cells: [
                /*DataCell(Text(
                  advance.paid == 1 ? "دفع" : "لم يدفع",
                  style: TextStyle(
                    color: advance.paid == 1 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                )),*/
                DataCell(Text(PaidCreditor.date)),
                DataCell(Text(PaidCreditor.amount.toString())),
                DataCell(Text(PaidCreditor.tel?.toString() ?? "")),
                DataCell(Text(PaidCreditor.name)),
              ]);
            }).toList(),
          ),
        );
      }),
    );
  }
}

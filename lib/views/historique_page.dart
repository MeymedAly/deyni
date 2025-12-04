import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/advance_controller.dart';

// ignore: use_key_in_widget_constructors
class HistoriquePage extends StatelessWidget {
  final AdvanceController controller = Get.put(AdvanceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('تاريخ الدين'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                decoration: const InputDecoration(
                  labelText: "ابحث بالرقم",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  controller.searchByTelAll(value); // call search
                },
              ),
            ),
            Expanded(
              child: GetBuilder<AdvanceController>(
                builder: (adv) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical, // ✅ لو الجدول عريض
                    child: DataTable(
                      headingRowColor:
                          MaterialStateProperty.all(Colors.blue.shade300),
                      headingTextStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
                      ),
                      border: const TableBorder(
                          verticalInside: BorderSide(width: -0)),
                      columns: const [
                        DataColumn(
                            label: Text("الحالة", textAlign: TextAlign.center)),
                        DataColumn(label: Text("التاريخ")),
                        DataColumn(label: Text("المبلغ")),
                        DataColumn(label: Text("الرقم")),
                        DataColumn(label: Text("الاسم")),
                      ],
                      rows: adv.searchResultsFromAll.map((advance) {
                        return DataRow(cells: [
                          DataCell(Text(
                            advance.paid == 1 ? "دفع" : "لم يدفع",
                            style: TextStyle(
                              color:
                                  advance.paid == 1 ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          )),
                          DataCell(Text(advance.date)),
                          DataCell(Text(advance.amount.toString())),
                          DataCell(Text(advance.tel?.toString() ?? "")),
                          DataCell(Text(advance.name)),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        )
        //Obx(() {
        // final list = controller.advances;
        /*if (controller.advances.isEmpty) {
          return const Center(
              child: Text('لا توجد سلف', style: TextStyle(fontSize: 22)));
        }*/
        //return
        //}),
        );
  }
}

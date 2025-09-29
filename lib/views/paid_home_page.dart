import 'package:deyni/controllers/paid_controller.dart';
import 'package:deyni/views/paid_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ignore: use_key_in_widget_constructors
class PaidHomePage extends StatelessWidget {
  final PaidController controller = Get.put(PaidController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => Get.to(() => const PaidPage()),
            child: const Text(
              "قضاء دين",
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
        title: const Text('الدين المدفوع'),
        /*bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'ابحث عن شخص',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (value) {
                  controller.searchAdvance(value);
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Obx(() => TextButton.icon(
                        icon: const Icon(Icons.date_range),
                        label: Text(controller.startDate.value == null
                            ? "من تاريخ"
                            : controller.startDate.value!
                                .toLocal()
                                .toString()
                                .split(' ')[0]),
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          controller.setStartDate(picked);
                        },
                      )),
                  Obx(() => TextButton.icon(
                        icon: const Icon(Icons.date_range),
                        label: Text(controller.endDate.value == null
                            ? "إلى تاريخ"
                            : controller.endDate.value!
                                .toLocal()
                                .toString()
                                .split(' ')[0]),
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          controller.setEndDate(picked);
                        },
                      )),
                ],
              ),
            ],
          ),
        ),*/
      ),
      body: Obx(() {
        final list = controller.paids;
        if (list.isEmpty) {
          return const Center(
              child:
                  Text('لا توجد دين تم دفعه', style: TextStyle(fontSize: 22)));
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal, // ✅ لو الجدول عريض
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.blue.shade100),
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
            rows: list.map((paid) {
              return DataRow(cells: [
                /*DataCell(Text(
                  advance.paid == 1 ? "دفع" : "لم يدفع",
                  style: TextStyle(
                    color: advance.paid == 1 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                )),*/
                DataCell(Text(paid.date)),
                DataCell(Text(paid.amount.toString())),
                DataCell(Text(paid.tel?.toString() ?? "")),
                DataCell(Text(paid.name)),
              ]);
            }).toList(),
          ),
        );
      }),
    );
  }
}

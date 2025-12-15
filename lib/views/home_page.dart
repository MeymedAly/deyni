import 'package:deyni/controllers/paid_controller.dart';
import 'package:deyni/views/add_edit_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/advance_controller.dart';

class HomePage extends StatelessWidget {
  final AdvanceController controller = Get.put(AdvanceController());
  final PaidController paidcontroller = Get.put(PaidController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.table_view),
            tooltip: "تصدير Excel",
            onPressed: controller.exportToExcel,
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: "تصدير PDF",
            onPressed: controller.exportToPDF,
          ),
          TextButton(
            onPressed: () => Get.to(() => const AddEditPage()),
            child: const Text(
              "إضافة دين",
              style: TextStyle(fontSize: 18, color: Colors.blue),
            ),
          ),
        ],
        leading: IconButton(
            onPressed: () => Get.back(), icon: const Icon(Icons.arrow_back)),
        title: const Text("قائمة السلف "),
      ),
      body: Column(
        children: [
          // البحث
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
                controller.searchByTel(value);
              },
            ),
          ),

          // الجدول
          Expanded(
            child: GetBuilder<AdvanceController>(
              builder: (adv) => SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text("إجراءات")),
                        DataColumn(label: Text("التاريخ")),
                        DataColumn(label: Text("المبلغ")),
                        DataColumn(label: Text("الرقم")),
                        DataColumn(label: Text("الاسم")),
                        DataColumn(label: Text("التاريخ النهائي")),
                      ],

                      // =============================
                      //     ✔️ R O W S   I C I
                      // =============================
                      rows: adv.searchResults.map((advance) {
                        // ---- CODE DATE LIMIT ----
                        bool isLate = false;

                        if (advance.deadline != null &&
                            advance.deadline!.isNotEmpty) {
                          DateTime limit = DateTime.parse(advance.deadline!);
                          isLate = limit.isBefore(DateTime.now());
                        }

                        return DataRow(
                          color: WidgetStateProperty.all(
                            isLate ? Colors.red.shade100 : Colors.white,
                          ),
                          cells: [
                            // ACTIONS
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.green),
                                      onPressed: () async {
                                        bool exist = await paidcontroller
                                            .isExist(advance.id!);
                                        if (exist) {
                                          Get.snackbar("إنتبه",
                                              "لا يمكن تغير هذا الدين لقد تم دفع جزء منه",
                                              colorText: Colors.red,
                                              snackPosition:
                                                  SnackPosition.BOTTOM);
                                        } else {
                                          Get.to(() =>
                                              AddEditPage(advance: advance));
                                        }
                                      }),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () async {
                                      bool exist = await paidcontroller
                                          .isExist(advance.id!);

                                      if (exist) {
                                        Get.snackbar("إنتبه",
                                            "لا يمكن حذف هذا الدين لقد تم دفع جزء منه",
                                            colorText: Colors.red,
                                            snackPosition:
                                                SnackPosition.BOTTOM);
                                      } else {
                                        controller.deleteAdvance(advance.id!);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),

                            DataCell(Text(advance.date)),
                            DataCell(Text(advance.amount.toString())),
                            DataCell(Text(advance.tel?.toString() ?? "")),
                            DataCell(Text(advance.name)),
                            DataCell(Text(advance.deadline ?? "-")),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

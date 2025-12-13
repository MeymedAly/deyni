import 'package:deyni/controllers/Creditor_controller.dart';
import 'package:deyni/controllers/PaidCreditor_controller.dart';
import 'package:deyni/models/Creditor.dart';
import 'package:deyni/views/edit_creditor.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Creditors extends StatelessWidget {
  final CreditorController controller = Get.put(CreditorController());
  final PaidCreditorController paidcontroller =
      Get.put(PaidCreditorController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.table_view, color: Colors.green),
            tooltip: "تصدير Excel",
            onPressed: controller.exportToExcel,
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
            tooltip: "تصدير PDF",
            onPressed: controller.exportToPDF,
          ),
          TextButton(
            onPressed: () => Get.to(() => const AddEditPagecreditor(
                  Creditor: null,
                )),
            child: const Icon(Icons.add, color: Colors.green),
          ),
        ],
        leading: IconButton(
            onPressed: () => Get.back(), icon: const Icon(Icons.arrow_back)),
        title: const Text("        قائمة الدا ئنين"),
      ),
      body: Column(
        children: [
          // 🔍 Zone de recherche
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: "ابحث بالرقم",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) => controller.searchByTel(value),
            ),
          ),

          // TABLEAU
          Expanded(
            child: GetBuilder<CreditorController>(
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

                      // ================================
                      //            ✔ ROWS ICI
                      // ================================
                      rows: adv.searchResults.map((Creditor creditor) {
                        bool isLate = false;

                        if (creditor.deadline != null &&
                            creditor.deadline!.isNotEmpty) {
                          DateTime limit = DateTime.parse(creditor.deadline!);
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
                                          .isExist(creditor.id!);
                                      if (exist) {
                                        Get.snackbar("إنتبه",
                                            "لا يمكن تغير هذا الدين لقد تم دفع جزء منه",
                                            colorText: Colors.red,
                                            snackPosition:
                                                SnackPosition.BOTTOM);
                                      } else {
                                        Get.to(() => AddEditPagecreditor(
                                              creditor: creditor,
                                              Creditor: null,
                                            ));
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () async {
                                      bool exist = await paidcontroller
                                          .isExist(creditor.id!);
                                      if (exist) {
                                        Get.snackbar("إنتبه",
                                            "لا يمكن حذف هذا الدين لقد تم دفع جزء منه",
                                            colorText: Colors.red,
                                            snackPosition:
                                                SnackPosition.BOTTOM);
                                      } else {
                                        controller.deleteCreditor(creditor.id!);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),

                            DataCell(Text(creditor.date)),
                            DataCell(Text(creditor.amount.toString())),
                            DataCell(Text(creditor.tel?.toString() ?? "")),
                            DataCell(Text(creditor.name)),
                            DataCell(Text(creditor.deadline ?? "-")),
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

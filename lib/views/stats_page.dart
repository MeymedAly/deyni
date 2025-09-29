import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/advance_controller.dart';

class StatsPage extends StatelessWidget {
  final AdvanceController controller = Get.find();
  @override
  Widget build(BuildContext context) {
    double total =
        controller.advances.fold(0, (sum, item) => sum + item.amount);
    int count = controller.advances.length;
    double totalpayer =
        controller.advancesPaids.fold(0, (sum, item) => sum + item.amount);
    double totalnonpayer =
        controller.advancesNoPaid.fold(0, (sum, item) => sum + item.amount);

    return Scaffold(
        appBar: AppBar(title: const Text("Dashboard Reporting")),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🔍 Filtres
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: "Nom",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) {
                        //controller.nameFilter.value = val;
                      },
                    ),
                  ),
                  /* const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.date_range),
                    onPressed: () async {
                      DateTimeRange? picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        controller.startDate.value = DateFormat("yyyy-MM-dd")
                            .format(picked.start) as DateTime?;
                        controller.endDate.value = DateFormat("yyyy-MM-dd")
                            .format(picked.end) as DateTime?;
                      }
                    },
                  )*/
                ],
              ),
              const SizedBox(height: 20),

              // 📊 Cartes de résumé
              Row(
                children: [
                  Expanded(child: _buildCard("Total", total)),
                  Expanded(child: _buildCard("Payé", totalpayer)),
                  Expanded(child: _buildCard("Non Payé", totalnonpayer)),
                ],
              ),

              const SizedBox(height: 20),

              // 🥧 Pie Chart
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(
                        value: totalpayer,
                        title: "Payé",
                        color: Colors.green,
                      ),
                      PieChartSectionData(
                        value: totalnonpayer,
                        title: "Non Payé",
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 📥 Export
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.exportToExcel();
                    },
                    icon: const Icon(Icons.table_chart),
                    label: const Text("Exporter Excel"),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.exportToPDF();
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("Exporter PDF"),
                  ),
                ],
              ),
            ],
          ),
        ));
  }

  Widget _buildCard(String title, double value) {
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(value.toStringAsFixed(2),
                style: const TextStyle(fontSize: 20, color: Colors.blue)),
          ],
        ),
      ),
    );
  }

  /*Scaffold(
      appBar: AppBar(title: const Text('إحصائيات السلف')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: const Icon(Icons.attach_money,
                    color: Colors.teal, size: 36),
                title:
                    const Text('المجموع الكلي', style: TextStyle(fontSize: 20)),
                subtitle: Text('$total MRU',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading:
                    const Icon(Icons.list_alt, color: Colors.orange, size: 36),
                title: const Text('عدد السلف', style: TextStyle(fontSize: 20)),
                subtitle: Text('$count',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );*/
}

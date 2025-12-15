import 'package:deyni/controllers/Creditor_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StatsCreditorPage extends StatelessWidget {
  final CreditorController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    double total =
        controller.creditors.fold(0, (sum, item) => sum + item.amount);
    double totalPaye =
        controller.CreditorPaids.fold(0, (sum, item) => sum + item.amount);
    double totalNonPaye =
        controller.CreditorNoPaid.fold(0, (sum, item) => sum + item.amount);
    double total1 = totalNonPaye + totalPaye;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        title: const Text(
          "Dashboard Reporting",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => controller.refreshCreditorStats(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Barre de recherche

            const SizedBox(height: 20),

            // 📊 Cartes modernes
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: "Total",
                    value: totalNonPaye + totalPaye,
                    icon: Icons.attach_money,
                    color: Colors.blueAccent,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    title: "Payé",
                    value: totalPaye,
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    title: "Non Payé",
                    value: total1 - totalPaye,
                    icon: Icons.warning,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 🥧 Pie Chart stylé
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Répartition des Creditors",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                            value: totalPaye,
                            color: Colors.green,
                            title: "Payé",
                            radius: 55,
                            titleStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                          PieChartSectionData(
                            value: totalNonPaye,
                            color: Colors.redAccent,
                            title: "Non Payé",
                            radius: 55,
                            titleStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 📥 Export boutons design
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _exportButton(Icons.table_chart, "Excel", Colors.blueAccent,
                    controller.exportToExcel),
                _exportButton(Icons.picture_as_pdf, "PDF", Colors.redAccent,
                    controller.exportToPDF),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _exportButton(
      IconData icon, String text, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(text),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final double value;
  final IconData icon;
  final Color color;

  const StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          SizedBox(height: 10),
          Text(title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 5),
          Text(
            value.toStringAsFixed(2),
            style: TextStyle(
                fontSize: 22, color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

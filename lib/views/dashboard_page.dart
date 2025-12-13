import 'package:deyni/controllers/advance_controller.dart';
import 'package:deyni/views/creditors.dart';
import 'package:deyni/views/historique_page.dart';
import 'package:deyni/views/home_page.dart';
import 'package:deyni/views/menu.dart';
import 'package:deyni/views/paid_home_page.dart';
import 'package:deyni/views/stats_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
/*import 'clients_page.dart';
import 'transactions_page.dart';
import 'reports_page.dart';
import 'settings_page.dart';*/

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});
  final AdvanceController controller = Get.put(AdvanceController());
  @override
  Widget build(BuildContext context) {
    //final DashboardController controller = Get.put(DashboardController());

    /*final pages = [
      HomePage(),
      HomePage(),
      HomePage(),
      HomePage(),
    ];*/

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard-لوحة التحكم"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Get.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              Get.changeThemeMode(
                  Get.isDarkMode ? ThemeMode.light : ThemeMode.dark);
            },
          )
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(12),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          DashboardCard(
              title: "الصفحة الرئيسية",
              icon: Icons.home,
              color: Colors.blue,
              onTap: () {
                controller.fetchAdvancesNoPaid();
                Get.to(() => HomePage());
              }),
          DashboardCard(
              title: "تاريخي",
              icon: Icons.history,
              color: const Color.fromARGB(255, 85, 84, 84),
              onTap: () {
                controller.fetchAdvances();
                Get.to(() => HistoriquePage());
              }),
          DashboardCard(
              title: "تقارير",
              icon: Icons.bar_chart,
              color: Colors.orange,
              onTap: () => Get.to(() => StatsPage())!
                  .then((_) => controller.refreshStats())

              //Get.to(() => StatsPage()),
              ),
          DashboardCard(
            title: "الدفع",
            icon: Icons.paid,
            color: Colors.green,
            onTap: () => Get.to(() => PaidHomePage()),
          ),
          DashboardCard(
            title: " الإعدادات",
            icon: Icons.settings,
            color: Colors.purple,
            onTap: () => Get.to(() => HistoriquePage()),
          ),
          DashboardCard(
              title: "الدائنين",
              icon: Icons.list,
              color: Colors.redAccent,
              onTap: () {
                controller.fetchAdvancesNoPaid();
                Get.to(() => SimpleMenu());
              }),
        ],
      ),
      /*bottomNavigationBar: BottomNavigationBar(
            currentIndex: controller.selectedIndex.value,
            onTap: (index) => controller.goToPage(index),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.person), label: "Clients"),
              BottomNavigationBarItem(
                  icon: Icon(Icons.attach_money), label: "Transactions"),
              BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart), label: "Reports"),
              BottomNavigationBarItem(
                  icon: Icon(Icons.settings), label: "Settings"),
            ],
          ),*/
      // تغيير الصفحة حسب الاختيار
      /*drawer: Drawer(
            child: pages[controller.selectedIndex.value],
          ),*/
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: color.withOpacity(0.1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:deyni/controllers/login_controller.dart';
import 'package:deyni/views/dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminLoginPage extends StatelessWidget {
  final AdminController controller = Get.put(AdminController());

  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passCtrl,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              child: Text("Login"),
              onPressed: () async {
                var admin = await controller.login(
                  emailCtrl.text.trim(),
                  passCtrl.text.trim(),
                );

                if (admin != null) {
                  Get.snackbar("Success", "Welcome Admin!");
                  Get.to(() => DashboardPage());
                } else {
                  Get.snackbar("Error", "Invalid credentials");
                }
              },
            )
          ],
        ),
      ),
    );
  }
}

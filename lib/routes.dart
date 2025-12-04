import 'package:deyni/AppRoute.dart';
import 'package:deyni/views/dashboard_page.dart';
import 'package:deyni/views/login_page.dart';
import 'package:deyni/views/register_page.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get.dart';

List<GetPage<dynamic>>? routes = [
  // GetPage(name: "/", page: () => LoginPage()),
  //GetPage(name: AppRoute.register, page: () => RegisterPage()),
  GetPage(
    name: "/",
    page: () => DashboardPage(),
  ),
];

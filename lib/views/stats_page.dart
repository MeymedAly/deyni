import 'package:deyni/local/local_controller.dart';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/advance_controller.dart';

class Home extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    myLocalController cotrollerLang = Get.find();

    return Scaffold(
        appBar: AppBar(title: Text("1".tr)),
        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Center(
              child: MaterialButton(
                color: Colors.green,
                textColor: Colors.white,
                onPressed: () {
                  cotrollerLang.changeLange("ar");
                },
                child: Text("2".tr),
              ),
            ),
            Center(
              child: MaterialButton(
                color: Colors.green,
                textColor: Colors.white,
                onPressed: () {
                  cotrollerLang.changeLange("en");
                },
                child: Text("3".tr),
              ),
            ),
          ]),
        ));
  }
  //export PATH="$PATH:/Users/admin/flutter/bin"
}

import 'dart:io';

import 'package:deyni/models/Creditor.dart';
import 'package:deyni/views/creditors.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;

import '../db/db_helper.dart';

var db = DBHelper();

class CreditorController extends GetxController {
  var creditors = <Creditor>[].obs;

  final creditor = Creditor;
  var CreditorNoPaid = <Creditor>[].obs;
  var CreditorPaids = <Creditor>[].obs;

  var searchResultss = <Creditor>[].obs;
  DBHelper dbHelper = DBHelper();
  int? nb = 0;

  // ✅ nouvelles variables pour filtrer par date
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();
  List<Creditor> searchResults = [];
  List<Creditor> searchResultsFromAll = [];
  @override
  void onInit() {
    fetchCreeditorsNoPaid();
    fetchCredittors();
    fetchCreeditorPaids();

    searchResults = CreditorNoPaid;
    searchResultsFromAll = creditors;
    super.onInit();
    Future.delayed(Duration(seconds: 1), checkDeadlines);
  }

  void searchByTel(String tel) {
    if (tel.isEmpty) {
      searchResults = CreditorNoPaid;
    } else {
      searchResults =
          creditors.where((a) => a.tel.toString().contains(tel)).toList();
    }
    update(); // refresh GetBuilder
  }

  void searchByTelAll(String tel) {
    if (tel.isEmpty) {
      searchResultsFromAll = creditors;
    } else {
      searchResultsFromAll =
          creditors.where((a) => a.tel.toString().contains(tel)).toList();
    }
    update(); // refresh GetBuilder
  }

  void fetchCredittors() async {
    var data = await dbHelper.getCreditor();
    creditors.assignAll(data);
    update();
  }

  void fetchCreeditorsNoPaid() async {
    var data = await dbHelper.getCredotorsNoPaid();
    CreditorNoPaid.assignAll(data);
    update();
  }

  void fetchCreeditorPaids() async {
    var data = await dbHelper.getCreditorsPaid();
    CreditorPaids.assignAll(data);
    update();
  }

  Future<Creditor?> fetchCreditorsByTel(int tel) async {
    var creditor = await dbHelper.getCredicorByTel(tel);
    return creditor;
  }

  void addCreditor(Creditor creditor) async {
    await dbHelper.insertCreditor(creditor);
    fetchCreeditorsNoPaid();
  }

  void deleteCreditor(int id) async {
    await dbHelper.deleteCreditor(id);
    fetchCreeditorsNoPaid();
  }

  void updateCreditor(Creditor creditor) async {
    await dbHelper.updateCreditor(creditor);
    fetchCreeditorsNoPaid();
  }

  void searchCreditors(String query) {
    if (query.isEmpty) {
      searchResults.assignAll(creditors);
    } else {
      searchResults
          .assignAll(creditors.where((e) => e.name.contains(query)).toList());
    }
  }

  Future<void> loadCreditorStats() async {
    creditors.value = await dbHelper.getCreditor();
    CreditorPaids.value = await dbHelper.getCreditorsPaid();
    CreditorNoPaid.value = await dbHelper.getCreditorsPaids();
  }

  void setStartDate(DateTime? date) {
    startDate.value = date;
  }

  void setEndDate(DateTime? date) {
    endDate.value = date;
  }

  List<double> getMonthlyPaid() {
    List<double> data = List.filled(12, 0);
    for (var item in CreditorPaids) {
      int month = DateTime.parse(item.date).month - 1;
      data[month] += item.amount;
    }
    return data;
  }

  List<double> getMonthlyUnpaid() {
    List<double> data = List.filled(12, 0);
    for (var item in CreditorNoPaid) {
      int month = DateTime.parse(item.date).month - 1;
      data[month] += item.amount;
    }
    return data;
  }

  Future<void> refreshCreditorStats() async {
    loadCreditorStats(); // recharge tout
  }

  // ============================

  // ✅ Export Excel
  Future<void> exportToExcel() async {
    var excel = Excel.createExcel();
    Sheet sheet = excel['creditors'];

    // En-têtes
    sheet.appendRow(["الرقم", "الاسم", "المبلغ", "التاريخ"]);

    // Données
    for (var adv in CreditorNoPaid) {
      sheet.appendRow([
        adv.tel ?? "",
        adv.name,
        adv.amount,
        adv.date,
      ]);
    }

    String dirs = "/storage/emulated/0/Download";
    //final dir = await getExternalStorageDirectory();
    String filePath = "$dirs/creditors.xlsx";
    File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);

    Get.snackbar("نجاح ✅", "تم حفظ الملف Excel:\n$filePath",
        snackPosition: SnackPosition.BOTTOM);
  }

  // ✅ Export PDF
  Future<void> exportToPDF() async {
    final pdf = pw.Document(title: 'Deyni', subject: 'test');
    // ✅ تحميل الخط العربي
    final fontData = await rootBundle.load("assets/fonts/Cairo-Regular.ttf");
    final ttf = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.Page(
          build: (pw.Context context) => pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.TableHelper.fromTextArray(
                  headers: ["التاريخ", "الرقم", "المبلغ", "الاسم"],
                  data: CreditorPaids.map((adv) {
                    return [
                      adv.date,
                      adv.tel?.toString(),
                      adv.amount.toString(),
                      adv.name,
                    ];
                  }).toList(),
                  cellStyle: pw.TextStyle(font: ttf, fontSize: 12),
                  headerStyle: pw.TextStyle(
                      font: ttf, fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              )),
    );
    String dirs = "/storage/emulated/0/Download";
    //final dir = await getExternalStorageDirectory();
    //String filePath = "${dir!.path}/advances.pdf";
    String filePath = "$dirs/creditors.pdf";
    File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(await pdf.save());

    Get.snackbar("نجاح ✅", "تم حفظ الملف PDF:\n$filePath",
        snackPosition: SnackPosition.BOTTOM);
  }

  void checkDeadlines() {
    final today = DateTime.now();

    for (var adv in creditors) {
      if (adv.deadline != null && adv.deadline!.isNotEmpty) {
        DateTime limit = DateTime.parse(adv.deadline!);

        if (limit.isBefore(today)) {
          // 🔔 ALERT
          Get.snackbar(
            "تنبيه هام",
            "لقد تجاوز الدين للعميل ${adv.name} التاريخ النهائي!",
            colorText: Colors.white,
            backgroundColor: Colors.red,
            snackPosition: SnackPosition.TOP,
          );
        }
      }
    }
  }
}
//
//Z88S65U4ND

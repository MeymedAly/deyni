import 'dart:io';

import 'package:deyni/models/Creditor.dart';
import 'package:deyni/models/PaidCreditor%20.dart';
import 'package:deyni/models/paid.dart';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;

import '../db/db_helper.dart';
import '../models/advance.dart';

class PaidCreditorController extends GetxController {
  var paidCredicors = <PaidCreditor>[].obs;
  var total = 0.obs;
  final paidCreditor = PaidCreditor;
  var advenceget_ = Creditor;
  var creditorsNoPaid = <Creditor>[].obs;
  var searchResults = <Creditor>[].obs;
  DBHelper dbHelper = DBHelper();

  // ✅ nouvelles variables pour filtrer par date
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();
  var searchQuery = ''.obs;

  @override
  void onInit() {
    fetchCreditorsNoPaid();
    fetchPaids();
    super.onInit();
  }

  void fetchPaids() async {
    var data = await dbHelper.getPaidCreditors();
    paidCredicors.assignAll(data);
  }

  void fetchCreditorsNoPaid() async {
    var data = await dbHelper.getCredotorsNoPaid();
    creditorsNoPaid.assignAll(data);
  }

  Future<Creditor?> fetchCreditorsByTel(int tel) async {
    var advance_ = await dbHelper.getCredicorByTel(tel);
    return advance_;
  }

  void addPainCreditor(PaidCreditor paid) async {
    await dbHelper.insertPaidCreditor(paid);
    fetchPaids();
  }

  void deleteCreditor(int id) async {
    await dbHelper.deleteCreditor(id);
    fetchCreditorsNoPaid();
  }

  void updateCreditor(Creditor creditor) async {
    await dbHelper.updateCreditor(creditor);
    fetchCreditorsNoPaid();
  }

  void updateCreditorPaid(int id, int paid) async {
    await dbHelper.updateACreditorPaid(id, paid);
    fetchCreditorsNoPaid();
    update();
  }

  Future<double> getTotalAmountByCreditor(int fkid) async {
    var total = await dbHelper.getTotalAmountByCreditor(fkid);
    return total;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setStartDate(DateTime? date) {
    startDate.value = date;
  }

  void setEndDate(DateTime? date) {
    endDate.value = date;
  }

  // ✅ Export Excel
  Future<void> exportToExcel() async {
    var excel = Excel.createExcel();
    Sheet sheet = excel['Creditors'];

    // En-têtes
    sheet.appendRow(["الرقم", "الاسم", "المبلغ", "التاريخ"]);

    // Données
    for (var adv in creditorsNoPaid) {
      sheet.appendRow([
        adv.tel ?? "",
        adv.name,
        adv.amount,
        adv.date,
      ]);
    }

    String dirs = "/storage/emulated/0/Download";
    //final dir = await getExternalStorageDirectory();
    String filePath = "$dirs/advances.xlsx";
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
                  data: creditorsNoPaid.map((adv) {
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
    String filePath = "$dirs/advances.pdf";
    File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(await pdf.save());

    Get.snackbar("نجاح ✅", "تم حفظ الملف PDF:\n$filePath",
        snackPosition: SnackPosition.BOTTOM);
  }

  Future<bool> isExist(int fkid) async {
    var exist = await dbHelper.existsPaidCreditor(fkid);
    return exist;
  }
}

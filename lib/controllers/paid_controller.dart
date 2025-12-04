import 'dart:io';

import 'package:deyni/models/paid.dart';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;

import '../db/db_helper.dart';
import '../models/advance.dart';

class PaidController extends GetxController {
  var paids = <Paid>[].obs;
  var total = 0.obs;
  final paid = Paid;
  var advenceget_ = Advance;
  var advancesNoPaid = <Advance>[].obs;
  var searchResults = <Advance>[].obs;
  DBHelper dbHelper = DBHelper();

  // ✅ nouvelles variables pour filtrer par date
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();
  var searchQuery = ''.obs;

  @override
  void onInit() {
    fetchAdvancesNoPaid();
    fetchPaids();
    super.onInit();
  }

  void fetchPaids() async {
    var data = await dbHelper.getPaids();
    paids.assignAll(data);
  }

  void fetchAdvancesNoPaid() async {
    var data = await dbHelper.getAdvancesNoPaid();
    advancesNoPaid.assignAll(data);
  }

  Future<Advance?> fetchAdvenceByTel(int tel) async {
    var advance_ = await dbHelper.getAdvanceByTel(tel);
    return advance_;
  }

  void addPaid(Paid paid) async {
    await dbHelper.insertPaid(paid);
    fetchPaids();
  }

  void deleteAdvance(int id) async {
    await dbHelper.deleteAdvance(id);
    fetchAdvancesNoPaid();
  }

  void updateAdvance(Advance advance) async {
    await dbHelper.updateAdvance(advance);
    fetchAdvancesNoPaid();
  }

  void updateAdvancePaid(int id, int paid) async {
    await dbHelper.updateAdvancePaid(id, paid);
    fetchAdvancesNoPaid();
    update();
  }

  Future<double> getTotalAmountByAdvence(int fkid) async {
    var total = await dbHelper.getTotalAmountByAdvence(fkid);
    return total;
  }
  /*void searchAdvance(String query) {
    if (query.isEmpty) {
      searchResults.assignAll(advances);
    } else {
      searchResults
          .assignAll(advances.where((e) => e.name.contains(query)).toList());
    }
  }*/

/*  void searchAdvanceByDate(DateTime startDate, DateTime endDate) {
    searchResults.assignAll(
      advances.where((e) {
        // Supposons que e.date est de type DateTime
        return e.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
            e.date.isBefore(endDate.add(const Duration(days: 1)));
      }).toList(),
    );
  }*/

  // ✅ Applique recherche + filtrage par date
  /*List<Advance> get filteredAdvances {
    return advances.where((a) {
      // filtre texte
      final matchText = searchQuery.value.isEmpty ||
          a.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          a.amount.toString().contains(searchQuery.value);

      // filtre dates
      final advanceDate = DateTime.tryParse(a.date);
      final matchDate = (startDate.value == null ||
              advanceDate!.isAfter(
                  startDate.value!.subtract(const Duration(days: 1)))) &&
          (endDate.value == null ||
              advanceDate!
                  .isBefore(endDate.value!.add(const Duration(days: 1))));

      return matchText && matchDate;
    }).toList();
  }*/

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
    Sheet sheet = excel['Advances'];

    // En-têtes
    sheet.appendRow(["الرقم", "الاسم", "المبلغ", "التاريخ"]);

    // Données
    for (var adv in advancesNoPaid) {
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
                  data: advancesNoPaid.map((adv) {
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
    var exist = await dbHelper.existsPaid(fkid);
    return exist;
  }
}

import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;

import '../db/db_helper.dart';
import '../models/advance.dart';

var db = DBHelper();

class AdvanceController extends GetxController {
  var advances = <Advance>[].obs;

  final advance = Advance;
  var advancesNoPaid = <Advance>[].obs;
  var advancesPaids = <Advance>[].obs;
  //var searchResults = <Advance>[].obs;
  DBHelper dbHelper = DBHelper();
  int? nb = 0;

  // ✅ nouvelles variables pour filtrer par date
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();
  List<Advance> searchResults = [];
  List<Advance> searchResultsFromAll = [];
  @override
  void onInit() {
    fetchAdvancesNoPaid();
    fetchAdvances();
    fetchAdvancesPaids();
    searchResults = advancesNoPaid;
    searchResultsFromAll = advances;
    super.onInit();
  }

  void searchByTel(String tel) {
    if (tel.isEmpty) {
      searchResults = advancesNoPaid;
    } else {
      searchResults =
          advancesNoPaid.where((a) => a.tel.toString().contains(tel)).toList();
    }
    update(); // refresh GetBuilder
  }

  void searchByTelAll(String tel) {
    if (tel.isEmpty) {
      searchResultsFromAll = advances;
    } else {
      searchResultsFromAll =
          advances.where((a) => a.tel.toString().contains(tel)).toList();
    }
    update(); // refresh GetBuilder
  }

/*Future<List<Advance>> populateDb(String code) async {
    List<Advance> pdvsconst = [];
    await db.getAdvances().then((rows) {
      for (var row in rows!) {
        pdvsconst.add(Advance.fromMap(row));
      }
    });
    nb = pdvsconst.length;
    update();
    return pdvsconst;
  }*/
  void fetchAdvances() async {
    var data = await dbHelper.getAdvances();
    advances.assignAll(data);
    update();
  }

  void fetchAdvancesNoPaid() async {
    var data = await dbHelper.getAdvancesNoPaid();
    advancesNoPaid.assignAll(data);
    update();
  }

  void fetchAdvancesPaids() async {
    var data = await dbHelper.getAdvancesPaids();
    advancesPaids.assignAll(data);
    update();
  }

  Future<Advance?> fetchAdvenceByTel(int tel) async {
    var advance = await dbHelper.getAdvanceByTel(tel);
    return advance;
  }

  void addAdvance(Advance advance) async {
    await dbHelper.insertAdvance(advance);
    fetchAdvancesNoPaid();
  }

  void deleteAdvance(int id) async {
    await dbHelper.deleteAdvance(id);
    fetchAdvancesNoPaid();
  }

  void updateAdvance(Advance advance) async {
    await dbHelper.updateAdvance(advance);
    fetchAdvancesNoPaid();
  }

  /*void updateAdvancePaid(int id, double amount) async {
    await dbHelper.updateAdvancePaid(id, amount);
  }*/

  void searchAdvance(String query) {
    if (query.isEmpty) {
      searchResults.assignAll(advances);
    } else {
      searchResults
          .assignAll(advances.where((e) => e.name.contains(query)).toList());
    }
  }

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
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }*/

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
}

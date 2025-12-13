import 'package:deyni/controllers/Creditor_controller.dart';
import 'package:deyni/controllers/PaidCreditor_controller.dart';
import 'package:deyni/controllers/paid_controller.dart';
import 'package:deyni/models/Creditor.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/advance_controller.dart';
import '../models/advance.dart';

class AddEditPagecreditor extends StatefulWidget {
  final Creditor? creditor;
  const AddEditPagecreditor({super.key, this.creditor, required Creditor});

  @override
  _AddEditPagecreditorState createState() => _AddEditPagecreditorState();
}

class _AddEditPagecreditorState extends State<AddEditPagecreditor>
    with SingleTickerProviderStateMixin {
  final CreditorController controller = Get.find();
  final PaidCreditorController paidcontroller = Get.find();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController amountController;
  late TextEditingController telController;
  late AnimationController _animationController;
  TextEditingController deadlineCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.creditor?.name ?? '');
    amountController =
        TextEditingController(text: widget.creditor?.amount.toString() ?? '');
    telController =
        TextEditingController(text: widget.creditor?.tel.toString() ?? '');
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _animationController.forward();
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var now = DateFormat('yyyy-MM-dd').format(DateTime.now());
    int paid = 0;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.creditor == null ? 'إضافة دائن' : 'تعديل السلفة')),
      body: FadeTransition(
        opacity: _animationController,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'اسم الشخص',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.person),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'الرجاء إدخال الاسم' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: telController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'رقم الهاتف',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'الرجاء إدخال رقم الهاتف' : null,
                ),
                TextField(
                  controller: deadlineCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "التاريخ النهائي",
                    prefixIcon: Icon(Icons.calendar_month),
                  ),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      deadlineCtrl.text =
                          picked.toIso8601String().substring(0, 10);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'المبلغ',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'الرجاء إدخال المبلغ' : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon:
                      Icon(widget.creditor == null ? Icons.add : Icons.update),
                  label: Text(widget.creditor == null ? 'إضافة' : 'تحديث'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      if (widget.creditor == null) {
                        controller.addCreditor(Creditor(
                          name: nameController.text,
                          tel: int.parse(telController.text),
                          amount: double.parse(amountController.text),
                          date: now,
                          paid: paid,
                          deadline: deadlineCtrl.text,
                        ));
                      } else {
                        bool exist =
                            await paidcontroller.isExist(widget.creditor!.id!);
                        if (exist) {
                          Get.snackbar("إنتبه",
                              "لا يمكن حذف هذا الدين لقد تم دفع جزء منه",
                              colorText: Colors.red,
                              snackPosition: SnackPosition.BOTTOM);
                        } else {
                          controller.updateCreditor(Creditor(
                            id: widget.creditor!.id,
                            name: nameController.text,
                            tel: int.parse(telController.text),
                            amount: double.parse(amountController.text),
                            date: now,
                            paid: paid,
                          ));
                        }
                      }
                      Get.back();
                    }
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

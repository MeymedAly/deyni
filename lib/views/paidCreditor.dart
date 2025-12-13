import 'package:deyni/controllers/PaidCreditor_controller.dart';

import 'package:deyni/models/Creditor.dart';
import 'package:deyni/models/PaidCreditor%20.dart' as prefix0;
import 'package:deyni/models/PaidCreditor%20.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class PaidCreditorPage extends StatefulWidget {
  final Creditor? creditor;
  const PaidCreditorPage({super.key, this.creditor});

  @override
  _PaidCreditorState createState() => _PaidCreditorState();
}

class _PaidCreditorState extends State<PaidCreditorPage>
    with SingleTickerProviderStateMixin {
  final PaidCreditorController controller = Get.put(PaidCreditorController());
  final _formKey = GlobalKey<FormState>();
  late TextEditingController amountController;
  late TextEditingController telController;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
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
    amountController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var now = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('قضاء سلفة')),
      body: FadeTransition(
        opacity: _animationController,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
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
                  icon: const Icon(Icons.update),
                  label: const Text('قضاء'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      Creditor? creditor;
                      creditor = await controller
                          .fetchCreditorsByTel(int.parse(telController.text));
                      double total = await controller.getTotalAmountByCreditor(
                        creditor!.id!,
                      );
                      double tot = creditor.amount - total;
                      if (tot < double.parse(amountController.text)) {
                        Get.snackbar("خطأ",
                            "المبلق الذي أدخلت أكبر من الدين أو الباقي من الدين",
                            snackPosition: SnackPosition.BOTTOM);
                      } else {
                        controller.addPainCreditor(PaidCreditor(
                            name: creditor.name,
                            fkidCreditor: creditor.id!,
                            tel: int.parse(telController.text),
                            amount: double.parse(amountController.text),
                            date: now));

                        //Total Paid After laste
                        double totalPaid =
                            await controller.getTotalAmountByCreditor(
                          creditor.id!,
                        );
                        if (totalPaid == creditor.amount) {
                          controller.updateCreditorPaid(creditor.id!, 1);
                        }

                        Get.back();
                      }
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

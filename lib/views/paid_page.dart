import 'package:deyni/controllers/paid_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../models/advance.dart';
import '../models/paid.dart';

class PaidPage extends StatefulWidget {
  final Advance? advance;
  const PaidPage({super.key, this.advance});

  @override
  _PaidPageState createState() => _PaidPageState();
}

class _PaidPageState extends State<PaidPage>
    with SingleTickerProviderStateMixin {
  final PaidController controller = Get.put(PaidController());
  final _formKey = GlobalKey<FormState>();
  late TextEditingController amountController;
  late TextEditingController telController;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    amountController =
        TextEditingController(text: widget.advance?.amount.toString() ?? '');
    telController =
        TextEditingController(text: widget.advance?.tel.toString() ?? '');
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
                      Advance? advence;
                      advence = await controller
                          .fetchAdvenceByTel(int.parse(telController.text));
                      double total = await controller.getTotalAmountByAdvence(
                        advence!.id!,
                      );
                      double tot = advence.amount - total;
                      if (tot < double.parse(amountController.text)) {
                        Get.snackbar("خطأ",
                            "المبلق الذي أدخلت أكبر من الدين أو الباقي من الدين",
                            snackPosition: SnackPosition.BOTTOM);
                      } else {
                        controller.addPaid(Paid(
                            name: advence.name,
                            fkidadvence: advence.id!,
                            tel: int.parse(telController.text),
                            amount: double.parse(amountController.text),
                            date: now));

                        // Total Paid After laste
                        double totalPaid =
                            await controller.getTotalAmountByAdvence(
                          advence.id!,
                        );
                        if (totalPaid == advence.amount) {
                          controller.updateAdvancePaid(advence.id!, 1);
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

class Advance {
  int? id;
  String name;
  int? tel;
  double amount;
  String date;
  int? paid;
  String? deadline;

  Advance(
      {this.id,
      required this.name,
      required this.tel,
      required this.amount,
      required this.date,
      required this.paid,
      this.deadline});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'tel': tel,
      'amount': amount,
      'date': date,
      'paid': paid,
      'deadline': deadline,
    };
  }

  factory Advance.fromMap(Map<String, dynamic> map) {
    return Advance(
      id: map['id'],
      name: map['name'],
      tel: map['tel'],
      amount: map['amount'],
      date: map['date'],
      paid: map['paid'],
      deadline: map['deadline'],
    );
  }
}

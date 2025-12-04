class Paid {
  int? id;
  String name;
  int? fkidadvence;
  int? tel;
  double amount;
  String date;

  Paid(
      {this.id,
      required this.name,
      required this.fkidadvence,
      required this.tel,
      required this.amount,
      required this.date});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'fkidadvence': fkidadvence,
      'tel': tel,
      'amount': amount,
      'date': date,
    };
  }

  factory Paid.fromMap(Map<String, dynamic> map) {
    return Paid(
      id: map['id'],
      name: map['name'],
      fkidadvence: map['fkidadvence'],
      tel: map['tel'],
      amount: map['amount'],
      date: map['date'],
    );
  }
}

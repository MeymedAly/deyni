class PaidCreditor {
  int? id;
  String name;
  int? fkidCreditor;
  int? tel;
  double amount;
  String date;

  PaidCreditor(
      {this.id,
      required this.name,
      required this.fkidCreditor,
      required this.tel,
      required this.amount,
      required this.date});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'fkidCreditor': fkidCreditor,
      'tel': tel,
      'amount': amount,
      'date': date,
    };
  }

  factory PaidCreditor.fromMap(Map<String, dynamic> map) {
    return PaidCreditor(
      id: map['id'],
      name: map['name'],
      fkidCreditor: map['fkidCreditor'],
      tel: map['tel'],
      amount: map['amount'],
      date: map['date'],
    );
  }
}

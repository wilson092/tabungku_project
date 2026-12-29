class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });

  final int id;
  final String title;
  final int amount;
  final String type;
  final String category;
  final DateTime date;

  bool get isIncome => type == 'pemasukan';

  factory MoneyTransaction.fromJson(Map<String, dynamic> json) =>
      MoneyTransaction(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String,
        amount: (json['amount'] as num).toInt(),
        type: json['type'] as String,
        category: json['category'] as String,
        date: DateTime.parse(json['date'] as String),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'amount': amount,
        'type': type,
        'category': category,
        'date': _dateString(date),
      };

  static String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

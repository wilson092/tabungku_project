import 'package:flutter_test/flutter_test.dart';
import 'package:tabungku_project/data/models/todo.dart';
import 'package:tabungku_project/data/models/transaction.dart';

void main() {
  test('mem-parsing data To-do sesuai kontrak API', () {
    final todo = Todo.fromJson({
      'id': 7,
      'title': 'Belajar API',
      'description': 'Latihan',
      'due_date': '2027-02-10',
      'completed': false,
    });

    expect(todo.id, 7);
    expect(todo.title, 'Belajar API');
    expect(todo.dueDate, DateTime(2027, 2, 10));
    expect(todo.completed, isFalse);
    expect(todo.toJson()['due_date'], '2027-02-10');
  });

  test('mem-parsing transaksi sesuai kontrak API', () {
    final transaction = MoneyTransaction.fromJson({
      'id': 9,
      'title': 'Uang saku',
      'amount': 123456,
      'type': 'pemasukan',
      'category': 'Uang saku',
      'date': '2027-02-11',
    });

    expect(transaction.id, 9);
    expect(transaction.amount, 123456);
    expect(transaction.isIncome, isTrue);
    expect(transaction.date, DateTime(2027, 2, 11));
    expect(transaction.toJson()['amount'], 123456);
  });
}

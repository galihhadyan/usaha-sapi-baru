enum TxType { income, expense }

class Tx {
  final String id;
  final String title;
  final int amount;
  final DateTime date;
  final TxType type;
  final String category;

  Tx({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'type': type.name,
        'category': category,
      };

  factory Tx.fromMap(Map<dynamic, dynamic> map) => Tx(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        amount: (map['amount'] as num?)?.toInt() ?? 0,
        date: DateTime.tryParse(map['date']?.toString() ?? '') ?? DateTime.now(),
        type: map['type'] == 'expense' ? TxType.expense : TxType.income,
        category: map['category']?.toString() ?? '',
      );
}

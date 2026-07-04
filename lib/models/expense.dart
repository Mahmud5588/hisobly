class Expense {
  final String id;
  final double amount;
  final String category;
  final DateTime dateTime;
  final String note;

  Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.dateTime,
    required this.note,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'dateTime': dateTime.toIso8601String(),
      'note': note,
    };
  }

  // Create from JSON
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      note: json['note'] as String,
    );
  }

  // Copy with for editing
  Expense copyWith({
    String? id,
    double? amount,
    String? category,
    DateTime? dateTime,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
    );
  }
}

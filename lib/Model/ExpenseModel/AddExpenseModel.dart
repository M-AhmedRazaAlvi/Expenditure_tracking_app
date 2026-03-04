class AddExpenseModel {
  int? id;
  final String category;
  final String subcategory;
  final String iconPath;
  final double amount;
  final DateTime date;

  AddExpenseModel({
    this.id,
    required this.category,
    required this.subcategory,
    required this.iconPath,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'subcategory': subcategory,
      'iconPath': iconPath,
      'amount': amount,
      'date': date.toIso8601String(),
    };
  }

  factory AddExpenseModel.fromMap(Map<String, dynamic> map) {
    return AddExpenseModel(
      id: map['id'],
      category: map['category'],
      subcategory: map['subcategory'],
      iconPath: map['iconPath'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
    );
  }
}

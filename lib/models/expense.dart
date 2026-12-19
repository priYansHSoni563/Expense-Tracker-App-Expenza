import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  String category;
  
  @HiveField(2)
  double amount;
  
  @HiveField(3)
  DateTime dateTime;
  
  @HiveField(4)
  String note;

  Expense({
    required this.id,
    required this.category,
    required this.amount,
    required this.dateTime,
    required this.note,
  });
}

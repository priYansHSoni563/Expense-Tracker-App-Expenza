import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import '../models/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  Box<Expense>? _box;
  List<Expense> _expenses = [];
  double _budgetLimit = 1000.0;
  String _currency = "\$"; // default currency

  List<Expense> get expenses => _expenses;
  double get budgetLimit => _budgetLimit;
  String get currency => _currency;

  ExpenseProvider() {
    loadExpenses();
  }

  Future<Box<Expense>> _getBox() async {
    if (_box != null && _box!.isOpen) {
      return _box!;
    }
    _box = await Hive.openBox<Expense>('expensesBox');
    return _box!;
  }

  Future<void> loadExpenses() async {
    final box = await _getBox();
    _expenses = box.values.toList();
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    HapticFeedback.mediumImpact();
    final box = await _getBox();
    await box.put(expense.id, expense);
    _expenses = box.values.toList();
    notifyListeners();
  }

  Future<void> editExpense(Expense expense) async {
    HapticFeedback.mediumImpact();
    final box = await _getBox();
    await box.put(expense.id, expense);
    _expenses = box.values.toList();
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    HapticFeedback.mediumImpact();
    final box = await _getBox();
    await box.delete(id);
    _expenses = box.values.toList();
    notifyListeners();
  }

  // Filtering methods
  List<Expense> filterByDay(DateTime day) {
    return _expenses
        .where(
          (e) =>
              e.dateTime.year == day.year &&
              e.dateTime.month == day.month &&
              e.dateTime.day == day.day,
        )
        .toList();
  }

  List<Expense> filterByWeek(DateTime weekDate) {
    DateTime startOfWeek = weekDate.subtract(
      Duration(days: weekDate.weekday - 1),
    );
    DateTime endOfWeek = startOfWeek.add(const Duration(days: 6));
    return _expenses
        .where(
          (e) =>
              e.dateTime.isAfter(
                startOfWeek.subtract(const Duration(days: 1)),
              ) &&
              e.dateTime.isBefore(endOfWeek.add(const Duration(days: 1))),
        )
        .toList();
  }

  List<Expense> filterByMonth(DateTime monthDate) {
    return _expenses
        .where(
          (e) =>
              e.dateTime.year == monthDate.year &&
              e.dateTime.month == monthDate.month,
        )
        .toList();
  }

  // Search expenses by keyword in note or category
  List<Expense> searchExpenses(String keyword) {
    return _expenses
        .where(
          (e) =>
              e.note.toLowerCase().contains(keyword.toLowerCase()) ||
              e.category.toLowerCase().contains(keyword.toLowerCase()),
        )
        .toList();
  }

  // Weekly total expense
  double totalWeeklyExpense(DateTime weekDate) {
    return filterByWeek(weekDate).fold(0.0, (sum, item) => sum + item.amount);
  }

  // Settings update
  void setBudgetLimit(double limit) {
    _budgetLimit = limit;
    notifyListeners();
  }

  void setCurrency(String currencySymbol) {
    _currency = currencySymbol;
    notifyListeners();
  }
}

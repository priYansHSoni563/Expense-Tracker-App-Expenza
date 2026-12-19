import 'package:expense/provider/expense_provider.dart';
import 'package:expense/widgets/neu_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import 'package:intl/intl.dart';

class ExpenseItem extends StatelessWidget {
  final Expense expense;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ExpenseItem({
    super.key,
    required this.expense,
    required this.onDelete,
    required this.onEdit,
  });

  String get formattedDate {
    return DateFormat("dd MMM yyyy").format(expense.dateTime);
  }

  String get formattedTime {
    return DateFormat("hh:mm a").format(expense.dateTime);
  }

  // Map category names to icons.
  IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.fastfood;
      case 'shopping':
        return Icons.shopping_cart;
      case 'bills':
        return Icons.receipt;
      case 'vimal':
        return CupertinoIcons.exclamationmark_triangle;
      case 'travel':
        return CupertinoIcons.airplane;
      default:
        return Icons.attach_money;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Slidable(
        key: Key(expense.id),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              borderRadius: BorderRadius.circular(10),
              onPressed: (context) => onDelete(),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: CupertinoIcons.delete,
              label: 'Delete',
            ),
          ],
        ),
        startActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              borderRadius: BorderRadius.circular(10),
              onPressed: (context) => onEdit(),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              icon: CupertinoIcons.pen,
              label: 'Edit',
            ),
          ],
        ),
        child: NeuCard(
          child: ListTile(
            leading: NeuCard(
              child: CircleAvatar(
                backgroundColor: Colors.transparent,
                child: Icon(
                  getCategoryIcon(expense.category),
                  color: Colors.black,
                ),
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        expense.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(formattedTime),
                  ],
                ),
                if (expense.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    expense.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formattedDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Consumer<ExpenseProvider>(
                      builder: (context, provider, child) => Text(
                        "${provider.currency} ${expense.amount.toStringAsFixed(2)}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

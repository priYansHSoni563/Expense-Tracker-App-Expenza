import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';

class AddExpenseBottomSheet extends StatefulWidget {
  final Expense? expense;
  final Function(Expense) onSubmit;

  const AddExpenseBottomSheet({
    super.key,
    this.expense,
    required this.onSubmit,
  });

  @override
  // ignore: library_private_types_in_public_api
  _AddExpenseBottomSheetState createState() => _AddExpenseBottomSheetState();
}

class _AddExpenseBottomSheetState extends State<AddExpenseBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _categoryController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _categoryController = TextEditingController(
      text: widget.expense?.category ?? '',
    );
    _amountController = TextEditingController(
      text: widget.expense != null ? widget.expense!.amount.toString() : '',
    );
    _noteController = TextEditingController(text: widget.expense?.note ?? '');
    _selectedDate = widget.expense?.dateTime ?? DateTime.now();
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _isIOS => Theme.of(context).platform == TargetPlatform.iOS;

  Future<void> _showCupertinoPicker({
    required CupertinoDatePickerMode mode,
    required DateTime initialDateTime,
    required ValueChanged<DateTime> onConfirm,
  }) async {
    DateTime tempDate = initialDateTime;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (modalContext) => Container(
        height: 280,
        color: CupertinoColors.systemBackground.resolveFrom(modalContext),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.pop(modalContext),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: CupertinoColors.destructiveRed),
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      onConfirm(tempDate);
                      Navigator.pop(modalContext);
                    },
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: mode,
                initialDateTime: initialDateTime,
                minimumDate: DateTime(2020),
                maximumDate: DateTime(2100),
                onDateTimeChanged: (val) => tempDate = val,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    HapticFeedback.mediumImpact();
    if (_isIOS) {
      await _showCupertinoPicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: _selectedDate,
        onConfirm: (picked) {
          setState(() {
            _selectedDate = DateTime(
              picked.year,
              picked.month,
              picked.day,
              _selectedDate.hour,
              _selectedDate.minute,
            );
          });
        },
      );
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    HapticFeedback.mediumImpact();
    if (_isIOS) {
      await _showCupertinoPicker(
        mode: CupertinoDatePickerMode.time,
        initialDateTime: _selectedDate,
        onConfirm: (picked) {
          setState(() {
            _selectedDate = DateTime(
              _selectedDate.year,
              _selectedDate.month,
              _selectedDate.day,
              picked.hour,
              picked.minute,
            );
          });
        },
      );
      return;
    }

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void _submit() {
    HapticFeedback.mediumImpact();
    if (_formKey.currentState!.validate()) {
      final expense = Expense(
        id:
            widget.expense?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        category: _categoryController.text,
        amount: double.parse(_amountController.text),
        dateTime: _selectedDate,
        note: _noteController.text,
      );
      widget.onSubmit(expense);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              Text(
                widget.expense == null ? "Add Expense" : "Update Expense",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              TextFormField(
                cursorColor: Colors.black,
                controller: _categoryController,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  labelText: "Category",
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator:
                    (value) =>
                        value == null || value.isEmpty
                            ? "Enter category"
                            : null,
              ),
              SizedBox(height: 20),
              TextFormField(
                cursorColor: Colors.black,
                controller: _amountController,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  labelText: "Amount",
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator:
                    (value) =>
                        value == null || value.isEmpty ? "Enter amount" : null,
              ),
              SizedBox(height: 20),
              TextFormField(
                cursorColor: Colors.black,
                controller: _noteController,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  labelText: "Note",
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
             SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Date: ${DateFormat.yMd().format(_selectedDate)}",
                    ),
                  ),
                  if (_isIOS)
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      onPressed: _pickDate,
                      child: const Text(
                        "Pick Date",
                        style: TextStyle(color: CupertinoColors.activeBlue),
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _pickDate,
                      child: const Text("Pick Date"),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Time: ${DateFormat.jm().format(_selectedDate)}",
                    ),
                  ),
                  if (_isIOS)
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      onPressed: _pickTime,
                      child: const Text(
                        "Pick Time",
                        style: TextStyle(color: CupertinoColors.activeBlue),
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _pickTime,
                      child: const Text("Pick Time"),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isIOS)
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                    onPressed: _submit,
                    child: Text(
                      widget.expense == null ? "Add Expense" : "Update Expense",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                )
              else
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    widget.expense == null ? "Add Expense" : "Update Expense",
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
          ),
        ),
      ),
    );
  }
}

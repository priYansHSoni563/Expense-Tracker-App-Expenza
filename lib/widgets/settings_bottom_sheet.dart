import 'package:expense/provider/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class SettingsBottomSheet extends StatefulWidget {
  const SettingsBottomSheet({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SettingsBottomSheetState createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
  late TextEditingController _budgetController;
  String _selectedCurrency = "\$";

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    _budgetController = TextEditingController(
      text: provider.budgetLimit.toString(),
    );
    _selectedCurrency = provider.currency;
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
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
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Settings",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              fillColor: Colors.white,
              filled: true,
              labelText: "Budget Limit",
              labelStyle: TextStyle(color: Colors.black),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          SizedBox(height: 10),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            initialValue: _selectedCurrency,
            items: [
              DropdownMenuItem(value: "\$", child: Text("Dollar \$")),
              DropdownMenuItem(value: "₹", child: Text("Rupess ₹")),
            ],
            onChanged: (val) {
              setState(() {
                _selectedCurrency = val!;
              });
            },
          ),

          const SizedBox(height: 16),
          // Spacer(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundColor: Colors.white,
              backgroundColor: Colors.black,
            ),
            onPressed: () {
              HapticFeedback.mediumImpact();
              double limit = double.tryParse(_budgetController.text) ?? 0.0;
              provider.setBudgetLimit(limit);
              provider.setCurrency(_selectedCurrency);
              Navigator.pop(context);
            },
            child: const Text("Save Settings"),
          ),
          SizedBox(height: 16),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

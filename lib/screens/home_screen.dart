import 'package:expense/models/expense.dart';
import 'package:expense/provider/expense_provider.dart';
import 'package:expense/utils/pdf_generator.dart';
import 'package:expense/widgets/add_expense_bottom_sheet.dart';
import 'package:expense/widgets/expense_bar_chart.dart';
import 'package:expense/widgets/expense_item.dart';
import 'package:expense/widgets/neu_card.dart';
import 'package:expense/widgets/neu_container.dart';
import 'package:expense/widgets/settings_bottom_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

enum FilterOption { day, week, month, all }

class _HomeScreenState extends State<HomeScreen> {
  FilterOption _selectedFilter = FilterOption.all;
  String _searchQuery = "";
  DateTime _filterDate = DateTime.now();
  late final TextStyle _titleStyle = GoogleFonts.notoSerifKhitanSmallScript();
  final DateFormat _dayFormat = DateFormat('EEE');

  List<Expense> _applyFilter(List<Expense> expenses) {
    List<Expense> filtered = List<Expense>.from(expenses);
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    if (_selectedFilter == FilterOption.day) {
      filtered = provider.filterByDay(_filterDate);
    } else if (_selectedFilter == FilterOption.week) {
      filtered = provider.filterByWeek(_filterDate);
    } else if (_selectedFilter == FilterOption.month) {
      filtered = provider.filterByMonth(_filterDate);
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (e) =>
                e.note.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                e.category.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
          )
          .toList();
    }
    // sort by date descending
    filtered.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return filtered;
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      child: NeuContainer(
        child: TextField(
          decoration: const InputDecoration(
            hintText: "Search expenses...",
            prefixIcon: Icon(CupertinoIcons.search),
            border: OutlineInputBorder(borderSide: BorderSide.none),
          ),
          onChanged: (val) {
            setState(() {
              _searchQuery = val;
            });
          },
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final gap = isMobile ? 10.0 : 16.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      child: Row(
        children: [
          Expanded(child: _buildFilterButton("All", FilterOption.all)),
          SizedBox(width: gap),
          Expanded(child: _buildFilterButton("Day", FilterOption.day)),
          SizedBox(width: gap),
          Expanded(child: _buildFilterButton("Week", FilterOption.week)),
          SizedBox(width: gap),
          Expanded(child: _buildFilterButton("Month", FilterOption.month)),
        ],
      ),
    );
  }

  Widget _buildBudgetAlert(double totalWeekly, double budgetLimit) {
    if (!(budgetLimit > 0 && totalWeekly > budgetLimit)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.exclamationmark_triangle,
              color: Colors.white,
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                "Budget limit exceeded!",
                style: TextStyle(color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection(
    ExpenseProvider provider,
    Map<String, double> weeklyData,
    double totalWeekly, {
    double? chartHeight,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBudgetAlert(totalWeekly, provider.budgetLimit),
        const SizedBox(height: 12),
        NeuCard(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              "Weekly Expense: ${provider.currency} ${totalWeekly.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: RepaintBoundary(
            child: ExpenseBarChart(
              weeklyData: weeklyData,
              budgetLimit: provider.budgetLimit,
              height: chartHeight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseCard(ExpenseProvider provider, Expense expense) {
    return ExpenseItem(
      expense: expense,
      onDelete: () => provider.deleteExpense(expense.id),
      onEdit: () {
        showModalBottomSheet(
          isScrollControlled: true,
          backgroundColor: Colors.grey[300],
          context: context,
          builder: (context) => AddExpenseBottomSheet(
            expense: expense,
            onSubmit: (editedExpense) => provider.editExpense(editedExpense),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.tray,
              size: 48,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 12),
            Text(
              "No expenses found",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseList(
    ExpenseProvider provider,
    List<Expense> expenses, {
    required bool useGrid,
    required bool shrinkWrap,
  }) {
    if (expenses.isEmpty) {
      return _buildEmptyState();
    }

    if (useGrid) {
      return GridView.builder(
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 88),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 128,
          crossAxisSpacing: 8,
          mainAxisSpacing: 4,
        ),
        itemCount: expenses.length,
        itemBuilder: (context, index) =>
            _buildExpenseCard(provider, expenses[index]),
      );
    }

    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: expenses.length,
      itemBuilder: (context, index) =>
          _buildExpenseCard(provider, expenses[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final expenses = _applyFilter(provider.expenses);
        // Prepare weekly data for bar chart (Sun to Sat)
        final Map<String, double> weeklyData = {
          "Sun": 0.0,
          "Mon": 0.0,
          "Tue": 0.0,
          "Wed": 0.0,
          "Thu": 0.0,
          "Fri": 0.0,
          "Sat": 0.0,
        };
        for (final expense in provider.expenses) {
          final day = _dayFormat.format(expense.dateTime);
          weeklyData[day] = (weeklyData[day] ?? 0) + expense.amount;
        }
        final totalWeekly = provider.totalWeeklyExpense(DateTime.now());

        return Scaffold(
          backgroundColor: const Color(0xFFE0E0E0),
          appBar: AppBar(
            backgroundColor: const Color(0xFFE0E0E0),
            title: Row(
              children: [
                Image.asset(
                  'lib/image/Icon Expenza.png',
                  height: isMobile ? 40 : 46,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'E x p e n z a',
                    style: _titleStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(CupertinoIcons.settings),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  showModalBottomSheet(
                    isScrollControlled: true,
                    backgroundColor: Colors.grey[300],
                    context: context,
                    builder: (context) => const SettingsBottomSheet(),
                  );
                },
              ),
              IconButton(
                icon: const Icon(CupertinoIcons.doc),
                onPressed: () async {
                  HapticFeedback.mediumImpact();
                  await PdfGenerator.exportPDF(
                    provider.expenses,
                    provider.currency,
                  );
                },
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight;

                // Landscape Tablet / Desktop: Split-pane dashboard
                if (width >= 900 && isLandscape) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(
                            child: _buildSummarySection(
                              provider,
                              weeklyData,
                              totalWeekly,
                              chartHeight: 320,
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              _buildSearchBar(),
                              _buildFilterRow(),
                              const SizedBox(height: 8),
                              Expanded(
                                child: ClipRect(
                                  child: _buildExpenseList(
                                    provider,
                                    expenses,
                                    useGrid: false,
                                    shrinkWrap: false,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Tablet Portrait (any width >= 600 in portrait): Clean vertical layout with 2-col grid
                if (width >= 600) {
                  final chartHeight = width >= 900 ? 360.0 : 300.0;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        _buildSearchBar(),
                        const SizedBox(height: 8),
                        _buildFilterRow(),
                        const SizedBox(height: 12),
                        _buildSummarySection(
                          provider,
                          weeklyData,
                          totalWeekly,
                          chartHeight: chartHeight,
                        ),
                        const SizedBox(height: 20),
                        _buildExpenseList(
                          provider,
                          expenses,
                          useGrid: false,
                          shrinkWrap: true,
                        ),
                      ],
                    ),
                  );
                }

                // Mobile (< 600): Compact single-column layout
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      _buildSearchBar(),
                      const SizedBox(height: 4),
                      _buildFilterRow(),
                      _buildSummarySection(
                        provider,
                        weeklyData,
                        totalWeekly,
                      ),
                      const SizedBox(height: 12),
                      _buildExpenseList(
                        provider,
                        expenses,
                        useGrid: false,
                        shrinkWrap: true,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          floatingActionButton: FloatingActionButton(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(90),
            ),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            onPressed: () {
              showModalBottomSheet(
                isScrollControlled: true,
                backgroundColor: Colors.grey[300],
                context: context,
                builder: (context) => AddExpenseBottomSheet(
                  onSubmit: (expense) {
                    HapticFeedback.mediumImpact();
                    provider.addExpense(expense);
                  },
                ),
              );
            },
            child: const Icon(CupertinoIcons.add),
          ),
        );
      },
    );
  }

  Widget _buildFilterButton(String label, FilterOption option) {
    final isSelected = _selectedFilter == option;
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        setState(() {
          _selectedFilter = option;
          _filterDate = DateTime.now();
        });
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: 8,
          vertical: isMobile ? 10 : 13,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade500,
              offset: const Offset(4, 4),
              blurRadius: 4,
            ),
            const BoxShadow(
              color: Colors.white,
              offset: Offset(-4, -4),
              blurRadius: 4,
            ),
          ],
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isMobile ? 14 : 15,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}

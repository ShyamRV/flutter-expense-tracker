import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../services/expense_store.dart';
import 'add_expense_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    widget.store.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final items = widget.store.monthItems;
        final totals = widget.store.totalsByCategory;
        final maxTotal = totals.values.fold<double>(0, (m, v) => v > m ? v : m);
        return Scaffold(
          appBar: AppBar(title: const Text('Expense Tracker')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => widget.store.shiftMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      DateFormat.yMMMM().format(widget.store.month),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => widget.store.shiftMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('This month'),
                      Text(
                        NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0)
                            .format(widget.store.monthTotal),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('By category', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final category in ExpenseCategory.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(width: 88, child: Text(category.label)),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: maxTotal == 0 ? 0 : totals[category]! / maxTotal,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(totals[category]!.round().toString()),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text('Entries', style: Theme.of(context).textTheme.titleMedium),
              if (items.isEmpty) const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: Text('No expenses this month.')),
              ),
              for (final item in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.title),
                  subtitle: Text('${item.category.label} · ${DateFormat.MMMd().format(item.date)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('₹${item.amount.toStringAsFixed(0)}'),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => widget.store.remove(item.id),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddExpenseScreen(store: widget.store),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

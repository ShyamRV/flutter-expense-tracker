import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  static const _key = 'expenses_v1';
  final List<Expense> _items = [];
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  DateTime get month => _month;

  List<Expense> get monthItems {
    final list = _items
        .where((item) => item.date.year == _month.year && item.date.month == _month.month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get monthTotal => monthItems.fold(0, (sum, item) => sum + item.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final map = {for (final category in ExpenseCategory.values) category: 0.0};
    for (final item in monthItems) {
      map[item.category] = map[item.category]! + item.amount;
    }
    return map;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _items
      ..clear()
      ..addAll(
        raw == null
            ? []
            : (jsonDecode(raw) as List<dynamic>)
                .map((item) => Expense.fromJson(item as Map<String, dynamic>)),
      );
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  void shiftMonth(int delta) {
    _month = DateTime(_month.year, _month.month + delta);
    notifyListeners();
  }

  Future<void> add(Expense expense) async {
    _items.add(expense);
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
    await _persist();
  }
}

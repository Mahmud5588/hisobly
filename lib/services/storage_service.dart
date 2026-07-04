import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class StorageService {
  static const String _keyExpenses = 'hisobly_expenses';

  // Load all expenses from SharedPreferences
  Future<List<Expense>> loadExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? expensesJson = prefs.getString(_keyExpenses);
      if (expensesJson == null) {
        return [];
      }
      final List<dynamic> decodedList = jsonDecode(expensesJson) as List<dynamic>;
      return decodedList
          .map((item) => Expense.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // Sort descending by default
    } catch (e) {
      // Return empty list on error
      print("Error loading expenses: $e");
      return [];
    }
  }

  // Save all expenses to SharedPreferences
  Future<bool> saveExpenses(List<Expense> expenses) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList =
          expenses.map((expense) => expense.toJson()).toList();
      final String encodedJson = jsonEncode(jsonList);
      return await prefs.setString(_keyExpenses, encodedJson);
    } catch (e) {
      print("Error saving expenses: $e");
      return false;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'models/expense.dart';
import 'services/storage_service.dart';
import 'constants/categories.dart';
import 'widgets/chart_section.dart';
import 'widgets/expense_form.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize date formatting
  await initializeDateFormatting('uz_UZ', null);
  runApp(const HisoblyApp());
}

class HisoblyApp extends StatelessWidget {
  const HisoblyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hisobly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0C20),
        primaryColor: const Color(0xFF8E2DE2),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8E2DE2),
          secondary: Color(0xFF00D2D3),
          surface: Color(0xFF1E1E38),
          onSurface: Colors.white,
        ),
        cardColor: const Color(0xFF1E1E38),
        dividerColor: Colors.white10,
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final StorageService _storageService = StorageService();
  List<Expense> _allExpenses = [];
  bool _isLoading = true;

  // Search and Filtering
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Load data from Storage
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    final loaded = await _storageService.loadExpenses();
    setState(() {
      _allExpenses = loaded;
      _isLoading = false;
    });
  }

  // Save data to Storage
  Future<void> _saveData() async {
    await _storageService.saveExpenses(_allExpenses);
  }

  // Add new expense
  void _addExpense(double amount, String category, DateTime dateTime, String note) {
    final newExpense = Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      amount: amount,
      category: category,
      dateTime: dateTime,
      note: note,
    );
    setState(() {
      _allExpenses.add(newExpense);
      // Sort immediately so newest is first
      _allExpenses.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    });
    _saveData();
  }

  // Edit existing expense
  void _editExpense(String id, double amount, String category, DateTime dateTime, String note) {
    setState(() {
      final index = _allExpenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _allExpenses[index] = _allExpenses[index].copyWith(
          amount: amount,
          category: category,
          dateTime: dateTime,
          note: note,
        );
        _allExpenses.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      }
    });
    _saveData();
  }

  // Delete expense
  void _deleteExpense(String id) {
    setState(() {
      _allExpenses.removeWhere((e) => e.id == id);
    });
    _saveData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Harajat o\'chirildi'),
        backgroundColor: Color(0xFFEE5253),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Calculate totals for quick summary
  double _getTodayTotal() {
    final now = DateTime.now();
    return _allExpenses
        .where((e) => e.dateTime.year == now.year && e.dateTime.month == now.month && e.dateTime.day == now.day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double _getWeekTotal() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = DateTime(monday.year, monday.month, monday.day);
    final endOfWeek = startOfWeek.add(const Duration(days: 7));
    return _allExpenses
        .where((e) => e.dateTime.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) && e.dateTime.isBefore(endOfWeek))
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double _getMonthTotal() {
    final now = DateTime.now();
    return _allExpenses
        .where((e) => e.dateTime.year == now.year && e.dateTime.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  // Open Form Dialog (Add / Edit)
  void _openExpenseForm({Expense? expense}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return ExpenseForm(
          existingExpense: expense,
          onSubmit: (amount, category, dateTime, note) {
            if (expense == null) {
              _addExpense(amount, category, dateTime, note);
            } else {
              _editExpense(expense.id, amount, category, dateTime, note);
            }
          },
        );
      },
    );
  }

  // Confirm delete dialog
  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E38),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('O\'chirishni tasdiqlash'),
          content: const Text('Ushbu harajatni butunlay o\'chirib tashlamoqchimisiz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Bekor qilish', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () {
                _deleteExpense(id);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEE5253)),
              child: const Text('O\'chirish', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'uz_UZ', symbol: 'so\'m', decimalDigits: 0);

    // Apply search and category filter for history list
    final filteredList = _allExpenses.where((e) {
      final matchesSearch = _searchQuery.isEmpty ||
          e.note.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.amount.toString().contains(_searchQuery);

      final matchesCategory = _selectedCategoryFilter == null || e.category == _selectedCategoryFilter;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C20), Color(0xFF1D1B44)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF8E2DE2)))
              : CustomScrollView(
                  slivers: [
                    // Header / App bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Xush kelibsiz!',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                    fontSize: 14,
                                  ),
                                ),
                                const Text(
                                  'Hisobly',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF8E2DE2).withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.add, color: Colors.white, size: 28),
                                onPressed: () => _openExpenseForm(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Quick Summary Panel (Today, Week, Month)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildSummaryCard(
                                'Bugun',
                                _getTodayTotal(),
                                const Color(0xFF00D2D3),
                                currencyFormatter,
                              ),
                              const SizedBox(width: 12),
                              _buildSummaryCard(
                                'Shu hafta',
                                _getWeekTotal(),
                                const Color(0xFF8E2DE2),
                                currencyFormatter,
                              ),
                              const SizedBox(width: 12),
                              _buildSummaryCard(
                                'Shu oy',
                                _getMonthTotal(),
                                const Color(0xFFFF6B6B),
                                currencyFormatter,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 24)),

                    // Charts Section (Graphs & Categories summary)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ChartSection(expenses: _allExpenses),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 28)),

                    // Expense History Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Harajatlar tarixi',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_selectedCategoryFilter != null || _searchQuery.isNotEmpty)
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                    _searchQuery = '';
                                    _selectedCategoryFilter = null;
                                  });
                                },
                                child: const Text(
                                  'Filtrni tozalash',
                                  style: TextStyle(color: Color(0xFF00D2D3), fontSize: 13),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 12)),

                    // Search & Filters Box
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            // Search bar
                            TextField(
                              controller: _searchController,
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Harajatlardan qidirish (izoh, summa...)',
                                hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                                prefixIcon: const Icon(Icons.search, color: Colors.white30),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, color: Colors.white30, size: 18),
                                        onPressed: () {
                                          _searchController.clear();
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: const Color(0xFF1E1E38).withOpacity(0.5),
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.04)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFF8E2DE2), width: 1),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Category Filter Chips
                            SizedBox(
                              height: 38,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: AppCategories.categories.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    // "Barchasi" chip
                                    final isSelected = _selectedCategoryFilter == null;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8.0),
                                      child: FilterChip(
                                        label: const Text('Barchasi', style: TextStyle(fontSize: 12)),
                                        selected: isSelected,
                                        onSelected: (selected) {
                                          setState(() {
                                            _selectedCategoryFilter = null;
                                          });
                                        },
                                        selectedColor: const Color(0xFF8E2DE2).withOpacity(0.3),
                                        checkmarkColor: const Color(0xFF8E2DE2),
                                        backgroundColor: const Color(0xFF1E1E38).withOpacity(0.5),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                          side: BorderSide(
                                            color: isSelected
                                                ? const Color(0xFF8E2DE2)
                                                : Colors.white.withOpacity(0.05),
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  final cat = AppCategories.categories[index - 1];
                                  final isSelected = _selectedCategoryFilter == cat.name;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: FilterChip(
                                      label: Text(cat.name, style: const TextStyle(fontSize: 12)),
                                      selected: isSelected,
                                      onSelected: (selected) {
                                        setState(() {
                                          _selectedCategoryFilter = selected ? cat.name : null;
                                        });
                                      },
                                      selectedColor: cat.color.withOpacity(0.2),
                                      checkmarkColor: cat.color,
                                      backgroundColor: const Color(0xFF1E1E38).withOpacity(0.5),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        side: BorderSide(
                                          color: isSelected ? cat.color : Colors.white.withOpacity(0.05),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    // Expense History List
                    filteredList.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1E38).withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                alignment: Alignment.center,
                                child: const Column(
                                  children: [
                                    Icon(Icons.receipt_long, color: Colors.white24, size: 48),
                                    SizedBox(height: 12),
                                    Text(
                                      'Harajatlar topilmadi',
                                      style: TextStyle(color: Colors.white38, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final expense = filteredList[index];
                                final categoryObj = AppCategories.getCategory(expense.category);
                                final formattedDate = _formatExpenseDate(expense.dateTime);

                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                                  child: Dismissible(
                                    key: Key(expense.id),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(right: 20),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEE5253),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Icon(Icons.delete, color: Colors.white, size: 28),
                                    ),
                                    confirmDismiss: (direction) async {
                                      _confirmDelete(expense.id);
                                      return false; // Handled manually
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E1E38).withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.04),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          // Icon Box
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: categoryObj.color.withOpacity(0.12),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              categoryObj.icon,
                                              color: categoryObj.color,
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          // Details
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  expense.note.isNotEmpty ? expense.note : categoryObj.name,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${categoryObj.name} • $formattedDate',
                                                  style: TextStyle(
                                                    color: Colors.white.withOpacity(0.4),
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          // Amount and Edit button
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                currencyFormatter.format(expense.amount),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.edit, color: Colors.white30, size: 16),
                                                    onPressed: () => _openExpenseForm(expense: expense),
                                                    padding: EdgeInsets.zero,
                                                    constraints: const BoxConstraints(),
                                                    visualDensity: VisualDensity.compact,
                                                  ),
                                                  const SizedBox(width: 12),
                                                  IconButton(
                                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 16),
                                                    onPressed: () => _confirmDelete(expense.id),
                                                    padding: EdgeInsets.zero,
                                                    constraints: const BoxConstraints(),
                                                    visualDensity: VisualDensity.compact,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                              childCount: filteredList.length,
                            ),
                          ),
                    const SliverToBoxAdapter(child: SizedBox(height: 80)),
                  ],
                ),
        ),
      ),
    );
  }

  // Helper widget to build summary card
  Widget _buildSummaryCard(String label, double amount, Color themeColor, NumberFormat formatter) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E38).withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.04), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: themeColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: themeColor,
                      blurRadius: 4,
                      spreadRadius: 1,
                    )
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatter.format(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // Format date helper in Uzbek
  String _formatExpenseDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final checkDate = DateTime(dt.year, dt.month, dt.day);

    final timeStr = DateFormat('HH:mm').format(dt);

    if (checkDate == today) {
      return 'Bugun, $timeStr';
    } else if (checkDate == yesterday) {
      return 'Kecha, $timeStr';
    } else {
      // e.g. "4-iyul, 12:45"
      final formattedDay = DateFormat('d-MMMM', 'uz_UZ').format(dt);
      return '$formattedDay, $timeStr';
    }
  }
}

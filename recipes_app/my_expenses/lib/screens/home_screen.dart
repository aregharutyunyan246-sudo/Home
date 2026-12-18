
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../data/expense_data.dart';
import '../widgets/expense_tile.dart';
import 'edit_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Expense> expenses =
      ExpenseData.getInitialExpenses();
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  Category selectedCategory = Category.food;
  Category? selectedFilter;

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }
  List<Expense> get filteredExpenses {
    if (selectedFilter == null) {
      return expenses;
    }
    return expenses
        .where((expense) =>
            expense.category == selectedFilter)
        .toList();
  }
  int get totalAmount {
    return filteredExpenses.fold(
      0,
      (sum, expense) => sum + expense.amount,
    );
  }
  void addExpense() {
    final title = titleController.text.trim();
    final amount = int.tryParse(amountController.text);
    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Լրացրեք անվանումը և ճիշտ գումար մուտքագրեք։',
          ),
        ),
      );
      return;
    }
    final expense = Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      category: selectedCategory,
    );
    setState(() {
      expenses.add(expense);
    });
    titleController.clear();
    amountController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ծախսը հաջողությամբ ավելացվեց։'),
      ),
    );
  }
  Future<void> editExpense(Expense expense) async {
    final newAmount = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (context) => EditExpenseScreen(
          amount: expense.amount,
        ),
      ),
    );
    if (newAmount == null || !mounted) return;
    setState(() {
      final index = expenses.indexWhere(
        (item) => item.id == expense.id,
      );
      if (index != -1) {
        expenses[index] = Expense(
          id: expense.id,
          title: expense.title,
          amount: newAmount,
          category: expense.category,
        );
      }
    });
  }
  void deleteExpense(Expense expense) {
    final originalIndex = expenses.indexWhere(
      (item) => item.id == expense.id,
    );
    if (originalIndex == -1) return;
    setState(() {
      expenses.removeAt(originalIndex);
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${expense.title} ջնջվեց։'),
        action: SnackBarAction(
          label: 'Վերադարձնել',
          onPressed: () {
            setState(() {
           final safeIndex = originalIndex < expenses.length
    ? originalIndex
    : expenses.length;
              expenses.insert(safeIndex, expense);
            });
          },
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Ընդամենը՝ $totalAmount դր.',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16, 16, 16, 8,
            ),
            child: TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Անվանում',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Գումար',
                suffixText: 'դր.',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payments),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Row(
              children: Category.values.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      '${category.emoji} ${category.title}',
                    ),
                    selected: selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: addExpense,
                icon: const Icon(Icons.add),
                label: const Text('Ավելացնել'),
              ),
            ),
          ),
          const Divider(),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Բոլորը'),
                  selected: selectedFilter == null,
                  onSelected: (selected) {
                    setState(() {
                      selectedFilter = null;
                    });
                  },
                ),
                const SizedBox(width: 8),
                ...Category.values.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        '${category.emoji} ${category.title}',
                      ),
                      selected: selectedFilter == category,
                      onSelected: (selected) {
                        setState(() {
                          selectedFilter =
                              selected ? category : null;
                        });
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredExpenses.isEmpty
                ? Center(
                    child: Text(
                      expenses.isEmpty
                          ? 'Դեռ ծախսեր չկան։\nԱվելացրեք ձեր առաջին ծախսը։'
                          : 'Այս category-ում ծախսեր չկան։',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: filteredExpenses.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 2);
                    },
                    itemBuilder: (context, index) {
                      final expense =
                          filteredExpenses[index];

                      return Dismissible(
                        key: ValueKey(expense.id),
                        direction: DismissDirection.horizontal,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 25),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 25),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (direction) {
                          deleteExpense(expense);
                        },
                        child: ExpenseTile(
                          expense: expense,
                          onTap: () {
                            editExpense(expense);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

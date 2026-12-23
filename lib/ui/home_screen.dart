import 'package:flutter/material.dart';
import 'package:nutrition_tracking/model/meal.dart';
import 'package:nutrition_tracking/model/nutrition.dart';
import 'package:nutrition_tracking/model/user.dart';
import 'package:nutrition_tracking/service/meal_service.dart';
import 'package:nutrition_tracking/service/summary_service.dart';
import 'package:nutrition_tracking/ui/meal_form.dart';
import 'package:nutrition_tracking/ui/weekly_screen.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key, required this.user});
  final User user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.now();
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;

    if (isToday) return 'Today';
    return '${date.day}/${date.month}/${date.year}';
  }

  final SummaryService summaryService = SummaryService();
  final MealService mealService = MealService();
  List<Meal> get meals =>
      mealService.getMealsForDate(widget.user, selectedDate);

  List<Widget> get mealLog {
    if (meals.isEmpty) {
      return [
        Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                'No meals logged on this day',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ),
          ),
        ),
      ];
    }
    return meals.map((meal) => MealCard(meal: meal,onEdit:()=> mealForm(meal),)).toList();
  }

  void mealForm([Meal? meal]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => MealForm(
          user: widget.user,
          date: selectedDate,
          meal: meal,
        ),
      ),
    );
    if (changed == true) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final int target = summaryService.dailyTarget(widget.user);
    final Nutrition totalNutrition = summaryService.totalNutrition(
      widget.user,
      selectedDate,
    );
    final int eaten = totalNutrition.calories.round();
    final int remaining = summaryService.calorieBalance(
      widget.user,
      selectedDate,
    );
    final DayStatus status = summaryService.getDayStatus(
      widget.user,
      selectedDate,
    );
    final bool showWarning = summaryService.hasWarning(
      widget.user,
      selectedDate,
    );
    final bool isOver = remaining < 0;
    return Scaffold(
      appBar: AppBar(
        title: Text("HOME"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WeeklyScreen(
                    user: widget.user,
                    date: selectedDate,
                  ),
                ),
              );
            },
            child: Text(
              'Weekly balance',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
          ),
          SizedBox(width: 16),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => mealForm(),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    selectedDate = selectedDate.subtract(Duration(days: 1));
                  });
                },
              ),
              Text(
                _formatDate(selectedDate),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    selectedDate = selectedDate.add(Duration(days: 1));
                  });
                },
              ),
            ],
          ),
          SizedBox(height: 16),

          CaloriesCard(
            target: target,
            eaten: eaten,
            isOver: isOver,
            remaining: remaining,
            status: status,
          ),

          if (showWarning) ...[
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange.shade900,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your calories today are outside your goal range.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MacroCard(
                  label: 'Protein',
                  grams: totalNutrition.protein,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: MacroCard(label: 'Carbs', grams: totalNutrition.carbs),
              ),
              SizedBox(width: 8),
              Expanded(
                child: MacroCard(label: 'Fat', grams: totalNutrition.fat),
              ),
              SizedBox(width: 8),
              Expanded(
                child: MacroCard(label: 'Fiber', grams: totalNutrition.fiber),
              ),
            ],
          ),

          SizedBox(height: 20),
          Text(
            'Meals',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          ...mealLog,

          SizedBox(
            height: 72,
          ), // space so last meal isn't hidden behind the + button
        ],
      ),
    );
  }
}

class CaloriesCard extends StatelessWidget {
  new({
    super.key,
    required this.target,
    required this.eaten,
    required this.isOver,
    required this.remaining,
    required this.status,
  });
  final int target;
  final int eaten;
  final bool isOver;
  final int remaining;
  final DayStatus status;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    'Target',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '$target',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    'Eaten',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '$eaten',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    isOver ? 'Over by' : 'Remaining',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${remaining.abs()}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isOver ? Colors.red : Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Text(
              'Status: ${status.label}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    // Warning Banner (only shown if hasWarning is true)
  }
}

class MacroCard extends StatelessWidget {
  const MacroCard({super.key, required this.label, required this.grams});

  final String label;
  final double grams;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          SizedBox(height: 4),
          Text(
            '${grams.round()}g',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal, required this.onEdit});
  final Meal meal;
   final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: ListTile(
          title: Text(
            meal.name,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${meal.nutrition.calories.round()} kcal',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),

              GestureDetector(
                onTap: onEdit,
                child: Text(
                  'Edit meal',
                  style: TextStyle(fontSize: 11, color: Colors.green[500]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

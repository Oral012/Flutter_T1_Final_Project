import 'package:flutter/material.dart';
import 'package:nutrition_tracking/model/user.dart';
import 'package:nutrition_tracking/service/goal_service.dart';
import 'package:nutrition_tracking/service/meal_service.dart';
import 'package:nutrition_tracking/service/summary_service.dart';
import 'package:nutrition_tracking/ui/widget/app_button.dart';

class WeeklyScreen extends StatelessWidget {
  WeeklyScreen({super.key, required this.user, required this.date});
  final User user;
  final DateTime date;

  final SummaryService summaryService = SummaryService();
  final MealService mealService = MealService();
  final GoalService goalService = GoalService();

  Widget dayCard(int index, DateTime day) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final hasMeals = mealService.getMealsForDate(user, day).isNotEmpty;
    final cal = summaryService.totalNutrition(user, day).calories.round();
    final status = summaryService.getDayStatus(user, day);
    final hasWarning = hasMeals && summaryService.hasWarning(user, day);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${dayNames[index]} ${day.day}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              hasMeals ? '$cal kcal' : '-',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: hasMeals ? Colors.black : Colors.grey[500],
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!hasMeals)
                  Text(
                    'No log',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else ...[
                  if (hasWarning) ...[
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange.shade800,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    status.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: hasWarning
                          ? Colors.orange.shade900
                          : Colors.green.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(
      date.year,
      date.month,
      date.day - (date.weekday - 1),
    );
    final weekDays = [
      for (int i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];

    final weeklyTarget = summaryService.weeklyTarget(user);
    final weeklyEaten = summaryService.weeklyCaloriesEaten(user, date).round();
    final weeklyBalance = summaryService.weeklyBalance(user, date);
    final weeksLeft = summaryService.weeksLeft(user, date);
    final bool isOver = weeklyBalance < 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Balance')),
      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Text(
            'Mon-Sun: ${monday.day}/${monday.month} - ${weekDays.last.day}/${weekDays.last.month}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Weekly Target',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '$weeklyTarget kcal',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Eaten this week',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '$weeklyEaten kcal',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Balance',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      isOver
                          ? 'Over by ${weeklyBalance.abs()}'
                          : '$weeklyBalance left',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isOver ? Colors.red : Colors.black,
                      ),
                    ),
                  ],
                ),
                if (weeksLeft != null) ...[
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Est. time left',
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                      Text(
                        '${weeksLeft.toStringAsFixed(1)} weeks',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Daily Breakdown',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          for (int i = 0; i < 7; i++) dayCard(i, weekDays[i]),
        ],
      ),
    );
  }
}

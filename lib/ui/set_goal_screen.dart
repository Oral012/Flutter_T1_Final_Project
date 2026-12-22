import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/user_profile.dart';
import '../model/weight_goal.dart';
import '../service/goal_service.dart';

class SetGoalScreen extends StatefulWidget {
  final UserProfile profile;
  final WeightGoal? initial;

  const SetGoalScreen({
    super.key,
    required this.profile,
    this.initial,
  });

  @override
  State<SetGoalScreen> createState() => _SetGoalScreenState();
}

class _SetGoalScreenState extends State<SetGoalScreen> {
  final service = GoalService();
  final target = TextEditingController();

  late GoalType type;
  late double rate;

  bool accepted = false;

  bool get maintain => type == GoalType.maintain;
  double get current => widget.profile.weightKg;
  double get limit => type.maxWeeklyRateKg(current);

  @override
  void initState() {
    super.initState();
    select(widget.initial?.type ?? GoalType.lose);
  }

  void select(GoalType value) {
    type = value;
    accepted = false;

    final old = widget.initial?.type == value
        ? widget.initial
        : null;

    target.text = old?.targetWeightKg?.toString() ?? '';

    rate = maintain
        ? 0
        : (old?.weeklyRateKg ?? 0.5)
            .clamp(0.1, limit)
            .toDouble();
  }

  @override
  void dispose() {
    target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;

    final parsed = double.tryParse(target.text.trim());
    final kg = parsed != null && parsed.isFinite ? parsed : null;

    final losing = type == GoalType.lose;

    final valid = maintain ||
        (kg != null &&
            kg >= 30 &&
            kg <= 250 &&
            (losing ? kg < current : kg > current) &&
            rate >= 0.1 &&
            rate <= limit);

    final goal = WeightGoal(
      type: type,
      targetWeightKg: maintain ? null : kg,
      weeklyRateKg: maintain ? null : rate,
    );

    final profile = widget.profile;

    final calories = service.calculateDailyTarget(
      profile,
      goal,
    );

    final weeks = valid
        ? service.calculateDurationWeeks(profile, goal)?.ceil()
        : null;

    final warning =
        service.isTargetBelowBaseline(profile, goal) && !accepted;

    final kcal = MaterialLocalizations.of(context)
        .formatDecimal(calories);

    Widget result(
      IconData icon,
      String text,
      String value,
    ) {
      return Row(
        children: [
          Icon(icon, color: green, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
          Text(
            value,
            style: TextStyle(
              color: green,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 84,
        leading: Center(
          child: IconButton.outlined(
            icon: const Icon(Icons.arrow_back, size: 20),
            tooltip: 'Back',
            onPressed: () => Navigator.pop(context),
            style: IconButton.styleFrom(
              side: const BorderSide(
                color: Color(0xFFD1E3D9),
              ),
            ),
          ),
        ),
        title: const Text('Set Goal'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Goal type selection
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6F2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                for (final item in GoalType.values)
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: EdgeInsets.zero,
                        backgroundColor: item == type
                            ? green
                            : Colors.transparent,
                        foregroundColor: item == type
                            ? Colors.white
                            : Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (type == item) return;

                        FocusScope.of(context).unfocus();

                        setState(() => select(item));
                      },
                      child: Text(
                        ['Lose', 'Maintain', 'Gain'][item.index],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          if (!maintain) ...[
            const Text('Target weight (kg)'),

            const SizedBox(height: 8),

            TextField(
              controller: target,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'e.g 50',
                suffixText: 'kg',
                errorMaxLines: 2,
                errorText: valid || target.text.isEmpty
                    ? null
                    : 'Enter 30–250 kg, '
                        '${losing ? "below" : "above"} '
                        '$current kg.',
              ),
              onChanged: (_) {
                setState(() => accepted = false);
              },
            ),

            const SizedBox(height: 24),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                const Text('Weekly rate (kg/week)'),
                Text(
                  '${rate.toStringAsFixed(2)} kg/week',
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            Slider(
              min: 0.1,
              max: limit,
              value: rate,
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 20,
              ),
              activeColor: const Color(0xFF4CAF82),
              thumbColor: green,
              divisions: math.max(
                1,
                ((limit - 0.1) * 100).round(),
              ),
              onChanged: (v) {
                setState(() {
                  rate = v == limit
                      ? limit
                      : math.min(
                          limit,
                          (v * 100).round() / 100,
                        );

                  accepted = false;
                });
              },
            ),

            Text(
              'Maximum for your weight: '
              '${limit.toStringAsFixed(2)} kg/week',
              style: Theme.of(context).textTheme.bodySmall,
            ),

            const SizedBox(height: 24),
          ],

          // Calorie result
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: const Color(0xFFEFF6F2),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  result(
                    Icons.local_fire_department_outlined,
                    'Daily calorie target',
                    '$kcal kcal',
                  ),

                  if (!maintain) ...[
                    const Divider(height: 26),

                    result(
                      Icons.schedule,
                      'Estimated time',
                      weeks == null
                          ? '—'
                          : '$weeks ${weeks == 1 ? "week" : "weeks"}',
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Warning
          if (warning) ...[
            const SizedBox(height: 16),

            Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: const Color(0xFFFFF3E5),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFF99500B),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            losing
                                ? 'Rate too aggressive'
                                : 'Calorie target adjusted',
                            style: const TextStyle(
                              color: Color(0xFF99500B),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Daily calorie target set to the '
                      'app minimum of $kcal kcal.',
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed: () {
                              if (!losing || rate <= 0.1) {
                                Navigator.pop(context);
                              } else {
                                setState(() => rate = 0.1);
                              }
                            },
                            child: const Text('Change'),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed: () {
                              setState(() => accepted = true);
                            },
                            child: const Text('Continue'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),

      // Save button
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: valid && !warning
                  ? () => Navigator.pop(context, goal)
                  : null,
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );
  }
}

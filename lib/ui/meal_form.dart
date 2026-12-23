import 'package:flutter/material.dart';
import 'package:nutrition_tracking/model/meal.dart';
import 'package:nutrition_tracking/model/user.dart';
import 'package:nutrition_tracking/service/meal_service.dart';
import 'package:nutrition_tracking/ui/shared/app_text_field.dart';

class MealForm extends StatefulWidget {
  const MealForm({
    super.key,
    required this.user,
    required this.date,
    this.meal,
  });
  final User user;
  final DateTime date;
  final Meal? meal;
  @override
  State<MealForm> createState() => _MealFormState();
}

class _MealFormState extends State<MealForm> {
  final MealService mealService = MealService();
  bool get isEdit => widget.meal != null;

  late final nameController = TextEditingController(
    text: widget.meal?.name ?? '',
  );
  late final caloriesController = TextEditingController(
    text: widget.meal?.nutrition.calories.toString() ?? '',
  );
  late final proteinController = TextEditingController(
    text: widget.meal?.nutrition.protein.toString() ?? '',
  );
  late final carbsController = TextEditingController(
    text: widget.meal?.nutrition.carbs.toString() ?? '',
  );
  late final fatController = TextEditingController(
    text: widget.meal?.nutrition.fat.toString() ?? '',
  );
  late final fiberController = TextEditingController(
    text: widget.meal?.nutrition.fiber.toString() ?? '',
  );
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    caloriesController.dispose();
    proteinController.dispose();
    carbsController.dispose();
    fiberController.dispose();
    fatController.dispose();
    super.dispose();
  }

  double? parsing(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    if (value == null) throw Exception('Please enter valid numbers');
    return value;
  }

  void save() {
    try {
      final double? cal = parsing(caloriesController);
      final double prot = parsing(proteinController) ?? 0;
      final double carbs = parsing(carbsController) ?? 0;
      final double fat = parsing(fatController) ?? 0;
      final double fiber = parsing(fiberController) ?? 0;

      if (isEdit) {
        mealService.editMeal(
          widget.user,
          widget.meal!.id,
          name: nameController.text.trim(),
          calories: cal,
          protein: prot,
          carbs: carbs,
          fat: fat,
          fiber: fiber,
        );
      } else {
        mealService.addMeal(
          widget.user,
          widget.date,
          nameController.text,
          calories: cal,
          protein: prot,
          fat: fat,
          carbs: carbs,
          fiber: fiber,
        );
      }
      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    }
  }

  void delete() {
    mealService.deleteMeal(widget.user, widget.meal!.id);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Meal' : 'Add Meal')),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          AppTextField(
            label: 'Food name',
            hintText: 'Boiyabasse',
            controller: nameController,
          ),
          SizedBox(height: 16),
          AppTextField(
            label: 'Calories',
            hintText: 'Optional',
            controller: caloriesController,
            suffixText: 'kcal',
            keyboardType: TextInputType.numberWithOptions(decimal: true),
          ),
          SizedBox(height: 6),
          Text(
            'Enter calories or nutrients. Leave calories empty to calculate them.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Protein (g)',
                  hintText: '0',
                  controller: proteinController,
                  suffixText: 'g',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  label: 'Carbs (g)',
                  hintText: '0',
                  controller: carbsController,
                  suffixText: 'g',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Fat  (g)',
                  hintText: '0',
                  controller: fatController,
                  suffixText: 'g',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  label: 'Fiber  (g)',
                  hintText: '0',
                  controller: fiberController,
                  suffixText: 'g',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade300),
              ),
              child: Text(
                error!,
                style: TextStyle(fontSize: 13, color: Colors.red.shade800),
              ),
            ),
          ],
                 SizedBox(height: 12,),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 50),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: save,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        
        ],
      ),
        bottomNavigationBar: isEdit
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: delete,
                child: const Text('Delete'),
              ),
            )
          : null,
    );
  }
}

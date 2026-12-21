import 'package:flutter/material.dart';
import '../model/user.dart';
import '../model/user_profile.dart';
import '../model/weight_goal.dart';
import 'set_goal_screen.dart';

class CreateProfileScreen extends StatefulWidget {
  final User? initial;
  const CreateProfileScreen({
    super.key,
    this.initial,
  });
  @override
  State<CreateProfileScreen> createState() =>
      _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final form = GlobalKey<FormState>();
  UserProfile? get old => widget.initial?.profile;
  late String name = widget.initial?.name ?? '';
  late Sex? sex = old?.sex;
  late ActivityLevel? activity = old?.activityLevel;
  late int age;
  late double height;
  late double weight;

  Widget number(String label,num? value,int min,int max,void Function(double) save, {
    bool integer = false,
  }) {
    return TextFormField(
      initialValue: value?.toString(),
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 2,
      ),
      keyboardType: TextInputType.numberWithOptions(
        decimal: !integer,
      ),
      validator: (s) {
        final n = double.tryParse(s ?? '');
        if (n == null || !n.isFinite || n < min || n > max) {
          return 'Enter $min–$max';
        }
        return integer && n % 1 != 0
            ? 'Use whole years'
            : null;
      },
      onSaved: (s) => save(double.parse(s!)),
    );
  }
  Future<void> next() async {
    FocusScope.of(context).unfocus();
    final state = form.currentState;
    if (state == null || !state.validate()) return;
    state.save();
    final profile = UserProfile(
      age: age,
      sex: sex!,
      heightCm: height,
      weightKg: weight,
      activityLevel: activity!,
    );
    final goal = await Navigator.push<WeightGoal>(
      context,
      MaterialPageRoute(
        builder: (_) => SetGoalScreen(
          profile: profile,
          initial: widget.initial?.weightGoal,
        ),
      ),
    );
    if (!mounted || goal == null) return;
    Navigator.pop(
      context, User(name: name, profile: profile, weightGoal: goal,),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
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
        title: Text(
          old == null ? 'Create Profile' : 'Edit Profile',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'These details help estimate your daily '
                  'calorie target.',
                ),
                const SizedBox(height: 24),
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                  ),
                  validator: (s) {
                    if (s == null || s.trim().isEmpty) {
                      return 'Enter your name';
                    }
                    return null;
                  },
                  onSaved: (s) => name = s!.trim(),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded( child: number('Age',old?.age,18,120,(n) => age = n.toInt(), integer: true,),),
                    const SizedBox(width: 12),
                    Expanded(child: DropdownButtonFormField<Sex>(
                        initialValue: sex,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Sex',),
                        items: const [
                          DropdownMenuItem(value: Sex.female,child: Text('Female'),),
                          DropdownMenuItem(value: Sex.male,child: Text('Male'),),
                        ],
                        onChanged: (v) => sex = v,
                        validator: (v) { return v == null ? 'Select sex' : null; },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: number('Height (cm)',old?.heightCm,60,260,(n) => height = n,),),
                    const SizedBox(width: 12),
                    Expanded(child: number('Weight (kg)',old?.weightKg,30,250,(n) => weight = n,),),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Activity level',
                  style: TextStyle( fontSize: 17,fontWeight: FontWeight.bold,),
                ),
                const SizedBox(height: 8),
                FormField<ActivityLevel>(
                  initialValue: activity,
                  validator: (v) {
                    return v == null
                        ? 'Choose an activity level'
                        : null;
                  },
                  onSaved: (v) => activity = v,
                  builder: (field) {
                    return Column(
                      children: [
                        for (final a in ActivityLevel.values)
                          Card(
                            elevation: 0,
                            color: field.value == a
                                ? const Color(0xFFD2F4E3)
                                : const Color(0xFFEFF6F2),
                            child: ListTile(
                              iconColor: green,
                              leading: Icon([
                                Icons.chair_outlined,
                                Icons.directions_walk,
                                Icons.directions_run,
                                Icons.fitness_center,
                              ][a.index]),
                              title: Text(['Low','Light','Moderate','High',][a.index]),
                              subtitle: Text(['Mostly sitting','1–3 days per week','3–5 days per week','Active most days',][a.index]),
                              trailing: Icon(
                                field.value == a
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: green,
                              ),
                              onTap: () {
                                field.didChange(a);
                              },
                            ),
                          ),
                        if (field.hasError)
                          Text(
                            field.errorText!,
                            style: const TextStyle(color: Colors.red,),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FilledButton.icon(
            onPressed: next,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Continue'),
          ),
        ),
      ),
    );
  }
}

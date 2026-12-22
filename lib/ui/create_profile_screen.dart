import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/user.dart';
import '../model/user_profile.dart';
import '../model/weight_goal.dart';
import 'set_goal_screen.dart';

class CreateProfileScreen extends StatefulWidget {
  final String username;

  const CreateProfileScreen({
    super.key,
    required this.username,
  });

  @override
  State<CreateProfileScreen> createState() =>
      _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  static const Color primaryColor = Color(0xFF006C48);
  static const Color inputColor = Color(0xFFF6F6F6);
  static const Color borderColor = Color(0xFF505050);

  final _formKey = GlobalKey<FormState>();

  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  Sex? _selectedSex;
  ActivityLevel? _selectedActivity;

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // Validate numeric input
  String? _validateNumber(
    String? value, {
    required String fieldName,
    required double min,
    required double max,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $fieldName';
    }

    final number = double.tryParse(value.trim());

    if (number == null || !number.isFinite) {
      return 'Please enter a valid number';
    }

    if (number < min || number > max) {
      return '$fieldName must be between '
          '${min.toInt()} and ${max.toInt()}';
    }

    return null;
  }

  // Input field decoration
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 14,
        color: Colors.grey,
      ),
      filled: true,
      fillColor: inputColor,
      errorMaxLines: 3,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: borderColor,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  // Field label
  Widget _buildLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 4,
        bottom: 4,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Colors.black,
        ),
      ),
    );
  }

  // Sex selection
  Widget _buildSexOption(Sex sex, String title) {
    final isSelected = _selectedSex == sex;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();

          setState(() {
            _selectedSex = sex;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor
                : inputColor,
            border: Border.all(
              color: isSelected
                  ? primaryColor
                  : borderColor,
              width: 1,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: isSelected
                  ? Colors.white
                  : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  // Activity level selection
  Widget _buildActivityOption(
    ActivityLevel level,
    String title,
    IconData icon,
  ) {
    final isSelected = _selectedActivity == level;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();

        setState(() {
          _selectedActivity = level;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(
          minHeight: 52,
        ),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE2F5EC)
              : inputColor,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : borderColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: primaryColor,
              size: 28,
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isSelected
                      ? primaryColor
                      : Colors.black,
                ),
              ),
            ),

            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: primaryColor,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  // Save user profile
  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check sex selection
    if (_selectedSex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your sex'),
        ),
      );
      return;
    }

    // Check activity selection
    if (_selectedActivity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select your activity level',
          ),
        ),
      );
      return;
    }

    // Create user profile
    final profile = UserProfile(
      age: int.parse(_ageController.text.trim()),
      sex: _selectedSex!,
      heightCm: double.parse(
        _heightController.text.trim(),
      ),
      weightKg: double.parse(
        _weightController.text.trim(),
      ),
      activityLevel: _selectedActivity!,
    );

    // Navigate to Set Goal Screen
    final goal = await Navigator.push<WeightGoal>(
      context,
      MaterialPageRoute(
        builder: (context) => SetGoalScreen(
          profile: profile,
        ),
      ),
    );

    if (!mounted || goal == null) return;

    // Get username from Welcome Screen
    final user = User(
      name: widget.username.trim(),
      profile: profile,
      weightGoal: goal,
    );

    // Return completed user
    Navigator.pop(context, user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,

          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 20,
          ),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    // Back button
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFD5E5DD),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          size: 20,
                          color: Color(0xFF183B2E),
                        ),
                      ),
                    ),

                    // App logo and name
                    Expanded(
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/icon.png',
                            width: 24,
                            height: 24,
                          ),

                          const SizedBox(width: 5),

                          const Flexible(
                            child: Text(
                              'Nutrition Tracking',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 42),
                  ],
                ),

                const SizedBox(height: 18),

                // Create Profile title
                const Text(
                  'Create Profile',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 14),

                // Age
                _buildLabel('Age'),

                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: _inputDecoration('e.g 18'),
                  validator: (value) => _validateNumber(
                    value,
                    fieldName: 'age',
                    min: 18,
                    max: 120,
                  ),
                ),

                const SizedBox(height: 14),

                // Sex
                _buildLabel('Sex'),

                Row(
                  children: [
                    _buildSexOption(Sex.male,'Male',),
                    _buildSexOption(Sex.female,'Female',),
                  ],
                ),

                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Height(cm)'),

                          TextFormField(
                            controller: _heightController,
                            keyboardType:
                                const TextInputType
                                    .numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction:
                                TextInputAction.next,
                            decoration:
                                _inputDecoration('e.g 160'),
                            validator: (value) =>
                                _validateNumber(
                              value,
                              fieldName: 'height',
                              min: 60,
                              max: 260,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 30),

                    // Weight
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Weight(kg)'),

                          TextFormField(
                            controller: _weightController,
                            keyboardType:
                                const TextInputType
                                    .numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction:
                                TextInputAction.done,
                            decoration:
                                _inputDecoration('e.g 50'),
                            validator: (value) =>
                                _validateNumber(
                              value,
                              fieldName: 'weight',
                              min: 30,
                              max: 250,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 35),

                // Activity Level
                const Text(
                  'Activity Level',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 24),

                // Low
                _buildActivityOption(
                  ActivityLevel.low,
                  'Low',
                  Icons.chair_outlined,
                ),

                // Light
                _buildActivityOption(
                  ActivityLevel.light,
                  'Light',
                  Icons.directions_walk,
                ),

                // High
                _buildActivityOption(
                  ActivityLevel.high,
                  'High',
                  Icons.directions_run,
                ),

                // Moderate
                _buildActivityOption(
                  ActivityLevel.moderate,
                  'Moderate',
                  Icons.fitness_center,
                ),

                const SizedBox(height: 6),

                // Create Account button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
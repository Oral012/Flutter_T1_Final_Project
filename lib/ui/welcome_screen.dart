import 'package:flutter/material.dart';

import 'create_profile_screen.dart';
import 'widget/app_button.dart';
import 'widget/app_text_field.dart';
import '../model/user.dart';
import 'home_screen.dart';
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  Future<void> _getStarted() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  FocusScope.of(context).unfocus();

  final username = usernameController.text.trim();

  final user = await Navigator.push<User>(
    context,
    MaterialPageRoute<User>(
      builder: (context) =>
          CreateProfileScreen(username: username),
    ),
  );

  if (!mounted || user == null) return;

  Navigator.pushReplacement<void, void>(
    context,
    MaterialPageRoute<void>(
      builder: (_) => HomeScreen(user: user),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),

                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Image.asset(
                              'assets/icon.png',
                              width: 15,
                              height: 15,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Transform.translate(
                                offset: const Offset(0, 2.8),
                                child: const Text(
                                  'Nutrition Tracking',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Welcome to our platform',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF183B2E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Input the information to continue '
                          'tracking your daily nutrition.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: Color(0xFF60756C),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(45),
                            child: Image.asset(
                              'assets/images/welcome.png',
                              height: 170,
                              width: 170,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Center(
                          child: Text(
                            'Nutrition Tracking',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const Center(
                          child: Text(
                            'Healthy, Tracking everyday',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),
                        AppTextField(
                          label: 'Username',
                          hintText: 'Enter your name',
                          controller: usernameController,
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your username';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) {
                            _getStarted();
                          },
                        ),
                        const SizedBox(height: 30),
                        const Spacer(),
                        AppButton(
                          label: 'Get Started',
                          icon: Icons.arrow_forward,
                          onPressed: _getStarted,
                        ),
                        const SizedBox(height: 70),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

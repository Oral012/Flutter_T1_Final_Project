import 'package:flutter/material.dart';
import '../model/user.dart';
import 'create_profile_screen.dart';
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() =>
      _WelcomeScreenState();
}
class _WelcomeScreenState extends State<WelcomeScreen> {
  User? draft;
  int slide = 0;
  static const slides = [
    (
      'Personalized nutrition, effortlessly tracked',
      'Log meals in seconds, balance protein, carbs, and fats, '
          'and stay hydrated toward your daily wellness goal.',
    ),
    (
      'See every macro at a glance',
      'Clear calorie rings and gentle daily reminders help you '
          'build lasting habits without strict dieting.',
    ),
    (
      'Tailored to your body and pace',
      'Set your personal calorie target based on your lifestyle, '
          'whether losing, maintaining, or gaining weight.',
    ),
  ];
  Future<void> openProfile() async {
    final result = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateProfileScreen(
          initial: draft,
        ),
      ),
    );
    if (mounted && result != null) {
      setState(() {
        draft = result;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final user = draft;
    final kg = user?.weightGoal.targetWeightKg;
    final green = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAF7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.eco,color: Color(0xFF4CAF82),size: 24,),
                  const SizedBox(width: 8),
                  const Text( 'Verdant',
                    style: TextStyle(fontSize: 17,fontWeight: FontWeight.bold,color: Color(0xFF1B2B25),),
                  ),
                  const Spacer(),
                  if (user == null)
                    TextButton(
                      onPressed: openProfile,
                      child: const Text('Skip',
                        style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(padding: const EdgeInsets.symmetric(vertical: 16,),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(24),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x101B2B25),
                                offset: Offset(0, 8),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                          child: const CustomPaint(size: Size.square(252),painter: _Bowl(),),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          user == null
                              ? slides[slide].$1
                              : 'Welcome, ${user.name}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24,height: 1.25,fontWeight: FontWeight.bold,color: Color(0xFF1B2B25),),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user == null
                              ? slides[slide].$2
                              : '${user.weightGoal.type.label}'
                                  '${kg == null ? "" : " · $kg kg"}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14,color: Color(0xFF4A5D55),height: 1.5,),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (user == null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < slides.length; i++)
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 48,
                        ),
                        style: IconButton.styleFrom(
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                        ),
                        tooltip: 'Step ${i + 1}',
                        onPressed: () {
                          setState(() {
                            slide = i;
                          });
                        },
                        icon: AnimatedContainer(
                          duration: const Duration(
                            milliseconds: 250,
                          ),
                          width: slide == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: slide == i
                                ? green
                                : const Color(0xFFD1DDD6),
                            borderRadius:
                                BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: openProfile,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF006C48),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(
                    Icons.arrow_forward,
                    size: 20,
                  ),
                  label: Text(
                    user == null
                        ? 'Get Started'
                        : 'Edit Profile',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _Bowl extends CustomPainter {
  const _Bowl();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 250,size.height / 250,);
    final brush = Paint();
    void oval(double x,double y,double w,double h,int color,) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y),width: w,height: h,),
        brush..color = Color(color),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 250, 250),
        const Radius.circular(18),
      ),
      brush..color = const Color(0xFFEAF6F1),
    );
    oval(125, 184, 196, 54, 0xFFF1DEC4);
    oval(126, 176, 132, 36, 0xFFD5BEA7);
    oval(125, 127, 156, 134, 0xFFCDDDCD);
    oval(120, 126, 144, 126, 0xFFFFFCF2);
    oval(125, 121, 156, 98, 0xFF9EBFA4);
    oval(125, 119, 148, 90, 0xFF487C44);
    for (double x = 75; x < 150; x += 19) {
      oval(x, 92, 37, 48, 0xFF729C4A);
      oval(x - 4, 86, 20, 30, 0xFF94B75B);
    }
    oval(154, 105, 56, 45, 0xFFF3B85D);
    oval(99, 140, 72, 39, 0xFFEAD1A3);
    oval(93, 109, 46, 52, 0xFFB7D661);
    oval(93, 109, 37, 45, 0xFFF4EF96);
    oval(93, 115, 22, 22, 0xFFAC6238);
    for (final p in [(169, 132),(180, 108),(148, 142),]) {
      oval(p.$1.toDouble(),p.$2.toDouble(),25,25,0xFFDE5541,);
      oval(p.$1 - 4.0,p.$2 - 5.0,8,5,0xFFFF9981,);
    }
    for (final p in [(120, 130),(134, 119),(132, 138),(116, 144),]) {
      oval(p.$1.toDouble(),p.$2.toDouble(),16,16,0xFF344F70,);
      oval(p.$1 - 2.0,p.$2 - 3.0,6,5,0xFF819AB9,);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(_Bowl oldDelegate) => false;
}

import 'package:uuid/uuid.dart';

import 'nutrition.dart';

class Meal {
  final String id;
  String name;
  Nutrition nutrition;
  final DateTime loggedAt;

  Meal({
    required this.name,
    required this.nutrition,
    required this.loggedAt,
  }) : id = const Uuid().v4();
}
import 'package:flutter/material.dart';

class AppDataProvider extends ChangeNotifier {
  final List<Map<String, String>> _workouts = [
    {
      'title': 'Upper Body Strength',
      'category': 'Strength',
      'specific': 'Upper Body',
      'duration': '45 mins',
      'date': '2026-03-19',
    },
    {
      'title': '5K Easy Run',
      'category': 'Cardio',
      'specific': 'Running',
      'duration': '30 mins',
      'date': '2026-03-18',
    },
  ];

  final List<Map<String, String>> _meals = [
    {
      'title': 'Oats and Eggs',
      'type': 'Breakfast',
      'calories': '420',
      'protein': '28',
      'carbs': '35',
      'fats': '14',
      'date': '2026-03-20',
    },
    {
      'title': 'Chicken Rice Bowl',
      'type': 'Lunch',
      'calories': '650',
      'protein': '45',
      'carbs': '60',
      'fats': '18',
      'date': '2026-03-19',
    },
  ];

  List<Map<String, String>> get workouts => _workouts;
  List<Map<String, String>> get meals => _meals;

  void addWorkout(Map<String, String> workout) {
    _workouts.add(workout);
    notifyListeners();
  }

  void updateWorkout(int index, Map<String, String> workout) {
    _workouts[index] = workout;
    notifyListeners();
  }

  void deleteWorkout(int index) {
    _workouts.removeAt(index);
    notifyListeners();
  }

  void addMeal(Map<String, String> meal) {
    _meals.add(meal);
    notifyListeners();
  }

  void updateMeal(int index, Map<String, String> meal) {
    _meals[index] = meal;
    notifyListeners();
  }

  void deleteMeal(int index) {
    _meals.removeAt(index);
    notifyListeners();
  }

  int get workoutCount => _workouts.length;
  int get mealCount => _meals.length;

  int get totalMealCalories {
    return _meals.fold<int>(
      0,
      (sum, meal) => sum + (int.tryParse(meal['calories'] ?? '0') ?? 0),
    );
  }

  int get totalPrograms => 3;

  List<Map<String, String>> get recentActivities {
    final List<Map<String, String>> activities = [];

    for (final workout in _workouts.reversed.take(2)) {
      activities.add({
        'title': workout['title'] ?? 'Workout',
        'subtitle':
            '${workout['category']} • ${workout['duration']} • ${workout['date']}',
        'type': 'workout',
      });
    }

    for (final meal in _meals.reversed.take(2)) {
      activities.add({
        'title': workoutOrMealTitle(meal['title']),
        'subtitle':
            '${meal['type']} • ${meal['calories']} kcal • ${meal['date']}',
        'type': 'meal',
      });
    }

    return activities.take(3).toList();
  }

  String workoutOrMealTitle(String? title) {
    if (title == null || title.isEmpty) return 'Activity';
    return title;
  }
}